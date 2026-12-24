#!/bin/bash
# Gets OldOS Plus ready to install from this Mac: downloads OldOS, adds the new features,
# checks that it compiles, and opens it in Xcode.
set -euo pipefail

REPO="Hacketti/oldos-plus"
APP_ID="com.hacketti.oldosplus"
COMMIT="7792e45f2c2bf12d9b2112b68b526072794627e2"
FOLDER="$HOME/OldOS-Plus"
PATCH_URL="${PATCH_URL:-https://raw.githubusercontent.com/$REPO/main/oldos-plus.patch}"
SOURCE_URL="${SOURCE_URL:-https://codeload.github.com/zzanehip/The-OldOS-Project/tar.gz/$COMMIT}"

XCODE="$(ls -d /Applications/Xcode*.app 2>/dev/null | head -1 || true)"
if [ -z "$XCODE" ]; then
  echo "Xcode isn't installed yet. Get it from the Mac App Store, open it once, then run this again."
  exit 1
fi
case "$(xcode-select -p 2>/dev/null || true)" in
  *Xcode*.app*) ;;
  *) export DEVELOPER_DIR="$XCODE/Contents/Developer" ;;
esac
if ! xcodebuild -version >/dev/null 2>&1 || ! xcodebuild -checkFirstLaunchStatus >/dev/null 2>&1; then
  echo "Open Xcode once, accept its terms and let it install the iOS part. Then run this again."
  exit 1
fi
xcodebuild -version

if [ -e "$FOLDER" ]; then
  OLD="$FOLDER-old-$(date +%Y%m%d-%H%M%S)"
  mv "$FOLDER" "$OLD"
  echo "Your earlier copy is now at $OLD"
fi
mkdir "$FOLDER"
cd "$FOLDER"

echo "Downloading OldOS (174 MB)..."
curl -fL --retry 3 --progress-bar -o source.tar.gz "$SOURCE_URL"
tar xzf source.tar.gz --strip-components 1
rm source.tar.gz

echo "Adding the new features..."
curl -fsSL --retry 3 -o oldos-plus.patch "$PATCH_URL"
patch -p1 --batch < oldos-plus.patch >/dev/null

PROJECT="OldOS/OldOS.xcodeproj/project.pbxproj"
APP_ID="$APP_ID" perl -pi -e 's/com\.zrc\.mbudgetbuddy/$ENV{APP_ID}/g; s/DEVELOPMENT_TEAM = \w+;/DEVELOPMENT_TEAM = "";/g' "$PROJECT"

echo "Checking that it builds. The first time takes a while, and it's normal to see nothing here..."
if xcodebuild build -project OldOS/OldOS.xcodeproj -scheme OldOS -configuration Release \
     -destination 'generic/platform=iOS' -derivedDataPath .check \
     -skipPackagePluginValidation -skipMacroValidation COMPILER_INDEX_STORE_ENABLE=NO \
     CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" > build.log 2>&1; then
  echo
  echo "It builds. Opening it in Xcode..."
  open OldOS/OldOS.xcodeproj
else
  echo
  echo "It didn't build yet. Copy everything between the lines and paste it to Claude:"
  echo "--------------------------------------------------"
  grep -E 'error:' build.log | sed "s#$FOLDER/##g" | sort -u | head -40 || true
  grep -qE 'error:' build.log || tail -15 build.log
  echo "--------------------------------------------------"
  exit 1
fi
