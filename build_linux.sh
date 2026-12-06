#!/usr/bin/env bash
# Build a standalone Linux version of the app with PyInstaller (folder build).
# Linux counterpart of build_exe.ps1; run it in WSL or on a Linux machine:
#   bash build_linux.sh
#
# Result: dist/linux/RVERemoteTiming/RVERemoteTiming plus its _internal
# folder, and the same folder packed as
# dist/linux/RVERemoteTiming-<version>-linux.tar.gz.
# tar.gz instead of zip: it keeps the executable bit of the program.
# Copy the archive to the target machine and unpack it with
#   tar -xzf RVERemoteTiming-<version>-linux.tar.gz
# Python is not needed there, but a desktop (X11 or Wayland with XWayland)
# is. The program looks for config.json in its own folder.
#
# PyInstaller is pinned here and only used for the build; it is not a
# dependency of the project.

set -euo pipefail

PYINSTALLER_VERSION="6.22.3"
NAME="RVERemoteTiming"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

# The .venv in the project folder belongs to Windows when the folder is
# shared with WSL (/mnt/c/...). Like run.sh, use a Linux environment outside
# of it. A value that is already set is kept.
export UV_PROJECT_ENVIRONMENT="${UV_PROJECT_ENVIRONMENT:-$HOME/.venvs/rve}"

# Separate folders from the Windows build, so the two never mix.
WORK="$ROOT/build/linux"
DIST="$ROOT/dist/linux"
mkdir -p "$WORK"

# Entry point of the program. rve_timing/__main__.py uses relative imports
# and main.py changes to its own folder, which is _internal in the build; so
# a small launcher starts in the folder of the program instead.
LAUNCHER="$WORK/launcher.py"
cat > "$LAUNCHER" <<'EOF'
import os
import sys

# Look up config.json next to the program, wherever it is started from.
os.chdir(os.path.dirname(sys.executable))

from rve_timing.__main__ import main

sys.exit(main())
EOF

uv run --with "pyinstaller==$PYINSTALLER_VERSION" python -m PyInstaller \
    --noconfirm \
    --clean \
    --windowed \
    --name "$NAME" \
    --paths "$ROOT" \
    --collect-data tzdata \
    --workpath "$WORK/pyinstaller" \
    --specpath "$WORK" \
    --distpath "$DIST" \
    "$LAUNCHER"

# Ship the example config next to the program as a starting point.
cp "$ROOT/config.example.json" "$DIST/$NAME/"

# Pack the folder for shipping, with the app version in the file name. The
# version is read from rve_timing/version.py (APP_VERSION).
VERSION="$(sed -n 's/^APP_VERSION *= *"\([^"]*\)".*/\1/p' "$ROOT/rve_timing/version.py")"
if [ -z "$VERSION" ]; then
    echo "APP_VERSION not found in rve_timing/version.py." >&2
    exit 1
fi
ARCHIVE="$DIST/$NAME-$VERSION-linux.tar.gz"
# The archive contains the folder RVERemoteTiming with the program inside.
tar -czf "$ARCHIVE" -C "$DIST" "$NAME"

echo "Built dist/linux/$NAME/$NAME"
echo "Packed to dist/linux/$NAME-$VERSION-linux.tar.gz"
