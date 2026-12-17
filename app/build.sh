#!/bin/bash
# Builds build/Wally.app and build/Wally.dmg. Needs uv, the Xcode command line tools, rsvg-convert, and the model in model/.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -e build ]; then echo "Move or delete the old build folder first."; exit 1; fi
APP=build/Wally.app
RES=$APP/Contents/Resources
mkdir -p $APP/Contents/MacOS $RES/python build/Wally.iconset build/dmg

swiftc -O -swift-version 5 -target arm64-apple-macos14.5 app/main.swift -o $APP/Contents/MacOS/Wally
strip $APP/Contents/MacOS/Wally
cp app/Info.plist $APP/Contents/
cp wally.py wally.html LICENSES.md $RES/
for size in 16 32 128 256 512; do
  rsvg-convert -w $size app/icon.svg -o build/Wally.iconset/icon_${size}x$size.png
  rsvg-convert -w $((size * 2)) app/icon.svg -o build/Wally.iconset/icon_${size}x$size@2x.png
done
iconutil -c icns build/Wally.iconset -o $RES/Wally.icns

# uv's Python runs from any folder. _sysconfigdata is left out because it names the folder of whoever built this.
uv python install --quiet 3.12
PYTHON=$(dirname "$(dirname "$(realpath "$(uv python find --system --managed-python 3.12)")")")
rsync -a --exclude __pycache__ --exclude '/include' --exclude '/share' --exclude '/lib/*tcl*' --exclude '/lib/*tk*' --exclude '/lib/thread*' \
  --exclude '/lib/pkgconfig' --exclude '/lib/python3.12/site-packages/*' --exclude '/lib/python3.12/test' --exclude '/lib/python3.12/idlelib' \
  --exclude '/lib/python3.12/tkinter' --exclude '/lib/python3.12/turtledemo' --exclude '/lib/python3.12/ensurepip' \
  --exclude '/lib/python3.12/pydoc_data' --exclude '/lib/python3.12/config-*' --exclude '_sysconfigdata*' --exclude '_tkinter*' \
  --include '/bin/python3.12' --exclude '/bin/*' "$PYTHON/" $RES/python/
install_name_tool -id @rpath/libpython3.12.dylib $RES/python/lib/libpython3.12.dylib 2>/dev/null # uv puts its own folder here
codesign --force --sign - $RES/python/lib/libpython3.12.dylib

# The packages, in the builds for the oldest macOS that MLX supports
uv export --quiet --frozen --no-dev --no-emit-project -o build/requirements.txt
MACOSX_DEPLOYMENT_TARGET=14.0 uv pip install --quiet --python-platform aarch64-apple-darwin --python-version 3.12 --only-binary :all: \
  --target build/packages -r build/requirements.txt
rsync -a --exclude '/bin' --exclude '/mlx/include' build/packages/ $RES/python/lib/python3.12/site-packages/
# Compiled ahead of time because a signed app must not change. Some packages include files for other Pythons, which fail harmlessly.
PYTHONDONTWRITEBYTECODE=1 $RES/python/bin/python3.12 -W ignore -m compileall -qq -j 0 --invalidation-mode unchecked-hash -s $RES/python/ $RES/python/lib/python3.12 || true

uv run mlx_lm.convert --model model --mlx-path $RES/model -q --q-bits 8 --trust-remote-code

if grep -rlaF "$HOME" $APP; then echo "The files above name your home folder. Not packaging them."; exit 1; fi

# With a Developer ID certificate, sign the way Apple's notary wants: every binary, hardened runtime, timestamped. Then run
# app/notarize.sh. Without one the signature is ad hoc, and macOS asks people to approve the app in System Settings.
SIGN=${SIGN:-$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application: .*\)"/\1/p' | head -1)}
if [ -n "$SIGN" ]; then
  find $RES/python -type f \( -name '*.so' -o -name '*.dylib' -o -name python3.12 \) -print0 |
    xargs -0 codesign --force --timestamp --options runtime --sign "$SIGN" 2>/dev/null
  codesign --force --timestamp --options runtime --sign "$SIGN" $APP
else
  codesign --force --sign - $APP
fi
codesign --verify --deep --strict $APP

cp -Rc $APP build/dmg/
ln -s /Applications build/dmg/Applications
hdiutil create -quiet -volname Wally -srcfolder build/dmg -format ULFO build/Wally.dmg
if [ -n "$SIGN" ]; then codesign --timestamp --sign "$SIGN" build/Wally.dmg; fi
echo "Signed by: ${SIGN:-nobody (ad hoc)}"
du -sh $APP build/Wally.dmg
