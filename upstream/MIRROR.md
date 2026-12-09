# Upstream source mirror

This directory is an automated mirror of [microsoft/FreeHand](https://github.com/microsoft/FreeHand)
`main` branch, synced by [`.github/workflows/build-windows.yml`](../.github/workflows/build-windows.yml).

- The exact synced commit is recorded in [`.upstream-commit`](.upstream-commit).
- The Windows port patch is **not** applied here; this tree is kept pristine so it stays a faithful mirror.
- The build job copies this tree, applies [`scripts/apply_windows_patch.py`](../scripts/apply_windows_patch.py),
  and compiles natively on `windows-latest`.

Do not edit files in this directory by hand — changes will be overwritten on the next upstream sync.
