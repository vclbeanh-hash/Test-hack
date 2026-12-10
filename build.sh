#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
OUT="$PWD/out"
PKG="$OUT/pkg"
BASE="$PKG/var/jb/Library/MobileSubstrate/DynamicLibraries"
mkdir -p "$BASE" "$PKG/DEBIAN"
xcrun --sdk iphoneos clang -arch arm64 -miphoneos-version-min=13.0 -fblocks -fobjc-arc -dynamiclib -framework Foundation -framework UIKit -framework QuartzCore -install_name @rpath/LEMMenu.dylib menu.m -o "$BASE/LEMMenu.dylib"
cat > "$BASE/LEMMenu.plist" <<'PLIST'
{ Filter = { Bundles = ("com.st.chwymfb4.u2game"); }; }
PLIST
cat > "$PKG/DEBIAN/control" <<'CONTROL'
Package: com.lem.chwy.diagnostic
Name: LEM V4.2 Diagnostic
Version: 4.2.0
Architecture: iphoneos-arm64
Description: Local hotfix diagnostic overlay; no combat modifications.
Maintainer: LEM
Section: Tweaks
CONTROL
chmod 755 "$BASE/LEMMenu.dylib"
dpkg-deb --root-owner-group -Zgzip -b "$PKG" "$OUT/LEM_V4.2_Diagnostic_rootless.deb"
dpkg-deb --info "$OUT/LEM_V4.2_Diagnostic_rootless.deb"
file "$BASE/LEMMenu.dylib"

cp "$BASE/LEMMenu.dylib" "$OUT/LEMMenu.dylib"
xcrun otool -D "$OUT/LEMMenu.dylib"
