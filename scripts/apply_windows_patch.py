#!/usr/bin/env python3
"""Apply the Windows-port adaptations to a clean microsoft/FreeHand checkout.

Idempotent: running it twice is a no-op. Works on string anchors, not line
numbers, so it survives ordinary upstream changes between releases.

Usage:
    python scripts/apply_windows_patch.py <path-to-upstream-source>
"""
from __future__ import annotations

import sys
from pathlib import Path

WIN_SHIM = '''"""Windows compatibility shim.

Freehand is written for POSIX: it shells out to bash, kills process groups, and uses fcntl locks. On Windows the
parts that do not need a POSIX kernel are kept working:

* ``os.killpg`` (absent on Windows) becomes a process-tree kill through ``taskkill /T /F``;
* ``signal.SIGKILL`` / ``SIGHUP`` (absent on Windows) are mapped to ``SIGTERM`` so that call sites referencing them
  do not raise ``AttributeError`` before the kill ever happens;
* ``os.getuid()`` (absent on Windows) returns a stable placeholder so the 0.1.5 private-home check in
  ``runtime/auth.py`` does not crash; Windows files have no POSIX owner, so the ownership test evaluates false and
  no ``chmod`` is attempted;
* stdout/stderr are reconfigured to UTF-8 so status glyphs (e.g. ``✗`` in ``doctor``) do not raise
  ``UnicodeEncodeError`` under the default Windows console code page;
* ``fcntl``-based advisory locks are already guarded by the call sites (``fcntl is None``), so nothing is done here.

This is a stopgap for the Windows preview build, not a port: the agent's bash tool still needs a real bash
(Git for Windows' Git Bash, or WSL) on PATH.
"""
from __future__ import annotations

import os
import signal
import subprocess
import sys


def _kill_tree(pid: int, sig: int) -> None:  # noqa: ARG001 - sig is POSIX-only; Windows kills the tree outright
    """Stand-in for ``os.killpg``: kill the process and everything it started."""
    if pid is None or pid <= 0:
        raise ProcessLookupError(pid)
    subprocess.run(["taskkill", "/F", "/T", "/PID", str(pid)],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)


def _getuid() -> int:
    """Stand-in for ``os.getuid`` on Windows, which has no POSIX user ids.

    Returns the current process id: a stable, non-zero value for the lifetime of the process. The 0.1.5 private-home
    logic compares it with ``path.stat().st_uid`` before calling ``chmod``; on Windows that comparison is false, so
    no POSIX permission change is attempted.
    """
    return os.getpid()


def _force_utf8_streams() -> None:
    """Use UTF-8 for console output even when the Windows code page is not UTF-8.

    Freehand prints status glyphs such as ``✗``; under the default cp1252 console these raise ``UnicodeEncodeError``
    and crash commands like ``doctor``. ``reconfigure`` is a no-op when the stream is redirected to a pipe that is
    already UTF-8.
    """
    for stream in (sys.stdout, sys.stderr):
        reconfigure = getattr(stream, "reconfigure", None)
        if reconfigure is not None:
            try:
                reconfigure(encoding="utf-8", errors="replace")
            except (ValueError, OSError):
                pass


def install() -> None:
    if os.name != "nt":
        return
    for name in ("SIGKILL", "SIGHUP", "SIGWINCH"):
        if not hasattr(signal, name):
            setattr(signal, name, signal.SIGTERM)
    if not hasattr(os, "killpg"):
        os.killpg = _kill_tree  # type: ignore[attr-defined]
    if not hasattr(os, "getuid"):
        os.getuid = _getuid  # type: ignore[attr-defined]
    _force_utf8_streams()
'''

patch_log: list[str] = []


def replace_once(path: Path, old: str, new: str, label: str,
                 applied_marker: str | None = None) -> None:
    text = path.read_text(encoding="utf-8")
    marker = applied_marker if applied_marker is not None else new
    if marker in text:
        patch_log.append(f"  skip  {label} (already applied)")
        return
    if old not in text:
        raise SystemExit(f"ERROR: anchor not found for [{label}] in {path}. "
                         f"Upstream changed; update scripts/apply_windows_patch.py.")
    path.write_text(text.replace(old, new, 1), encoding="utf-8")
    patch_log.append(f"  ok    {label}")


def main() -> int:
    if len(sys.argv) < 2:
        raise SystemExit("usage: apply_windows_patch.py <upstream-source-dir>")
    root = Path(sys.argv[1]).resolve()
    if not (root / "src" / "freehand").is_dir():
        raise SystemExit(f"ERROR: {root} does not look like a FreeHand source tree")

    print(f"Applying Windows port patches to {root}")

    # 1. desktop/main.js — platform-aware install hint + bundled CLI path + PATH lookup
    main_js = root / "desktop" / "main.js"
    replace_once(
        main_js,
        'const INSTALL = "curl -LsSf https://raw.githubusercontent.com/microsoft/FreeHand/main/install.sh | sh";',
        'const INSTALL = process.platform === "win32"\n'
        '  ? "pip install freehand-ai   (Python 3.10+, requires bash on PATH)"\n'
        '  : "curl -LsSf https://raw.githubusercontent.com/microsoft/FreeHand/main/install.sh | sh";',
        "main.js: install hint",
    )
    replace_once(
        main_js,
        'const bundled = path.join(process.resourcesPath || __dirname, "freehand", "freehand");',
        'const bundled = path.join(process.resourcesPath || __dirname, "freehand",\n'
        '    process.platform === "win32" ? "freehand.exe" : "freehand");',
        "main.js: bundled CLI path",
    )
    replace_once(
        main_js,
        'const candidate = path.join(dir, "freehand");',
        'const candidate = path.join(dir, process.platform === "win32" ? "freehand.exe" : "freehand");',
        "main.js: PATH lookup",
    )

    # 2. desktop/package.json — add electron-builder win target
    pkg = root / "desktop" / "package.json"
    win_block = (
        '    "win": {\n'
        '      "icon": "build/icon.png",\n'
        '      "target": [\n'
        '        { "target": "nsis", "arch": ["x64"] },\n'
        '        { "target": "zip", "arch": ["x64"] }\n'
        '      ],\n'
        '      "artifactName": "${productName}-${version}-win-${arch}.${ext}"\n'
        '    },\n'
    )
    replace_once(pkg, '    "extraResources": [', win_block + '    "extraResources": [',
                 "package.json: win target", applied_marker='"artifactName": "${productName}-${version}-win-${arch}.${ext}"')

    # 3. src/freehand/__init__.py — activate shim
    init_py = root / "src" / "freehand" / "__init__.py"
    replace_once(
        init_py,
        '"""Freehand: an agent harness that leaves the decisions to the model."""\n\n',
        '"""Freehand: an agent harness that leaves the decisions to the model."""\n\n'
        'from freehand import _win\n\n'
        '_win.install()\n\n',
        "__init__.py: activate shim",
        applied_marker="_win.install()",
    )

    # 4. src/freehand/_win.py — new file
    shim = root / "src" / "freehand" / "_win.py"
    if shim.exists():
        patch_log.append("  skip  _win.py (already present)")
    else:
        shim.write_text(WIN_SHIM, encoding="utf-8")
        patch_log.append("  ok    _win.py (new file)")

    # 5. src/freehand/cli.py — remove the win32 hard block
    cli_py = root / "src" / "freehand" / "cli.py"
    old_block = (
        '    if sys.platform == "win32" and not any(a in ("-h", "--help", "--version") for a in raw):\n'
        '        print(\n'
        '            "Freehand does not run natively on Windows yet (it requires POSIX bash).\\n"\n'
        '            "Run Freehand inside WSL2 instead:\\n"\n'
        '            "  1. PowerShell: wsl --install\\n"\n'
        '            "  2. Inside WSL2: "\n'
        '            "curl -LsSf https://raw.githubusercontent.com/microsoft/FreeHand/main/install.sh | sh",\n'
        '            file=sys.stderr,\n'
        '        )\n'
        '        return 2\n'
    )
    new_block = (
        '    if sys.platform == "win32" and not any(a in ("-h", "--help", "--version") for a in raw):\n'
        '        # Windows preview build: the interface, sessions and model calls run natively; the agent\'s one tool runs\n'
        '        # `bash -lc`, so tool calls need a bash on PATH (Git for Windows\' Git Bash, or WSL\'s bash).\n'
        '        if not shutil.which("bash"):\n'
        '            print(\n'
        '                "warning: no bash found on PATH. Freehand\'s tool calls run through bash; install Git for Windows "\n'
        '                "(Git Bash) or WSL and reopen the app, or the model can chat but not run commands.\\n",\n'
        '                file=sys.stderr,\n'
        '            )\n'
    )
    replace_once(cli_py, old_block, new_block, "cli.py: remove win32 hard block")

    # 6. src/freehand/runtime/agent.py — Windows-safe default workdir
    agent_py = root / "src" / "freehand" / "runtime" / "agent.py"
    replace_once(
        agent_py,
        'cwd = self.cfg.get("workdir") or "/app"',
        'cwd = self.cfg.get("workdir") or ("." if os.name == "nt" else "/app")',
        "agent.py: Windows workdir",
    )

    print("\n".join(patch_log))
    print("Windows patches applied successfully.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
