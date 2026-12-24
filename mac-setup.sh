#!/bin/bash
# Gets OldOS Plus ready to install from this Mac: downloads OldOS, adds the new features,
# builds it, and leaves an .ipa file plus the Xcode project in ~/OldOS-Plus.
# Running it again updates that folder in place.
set -euo pipefail

REPO="Hacketti/oldos-plus"
APP_ID="com.hacketti.oldosplus"
COMMIT="7792e45f2c2bf12d9b2112b68b526072794627e2"
FOLDER="$HOME/OldOS-Plus"
# GitHub's API, because its plain file links can be several minutes out of date.
PATCH_URL="${PATCH_URL:-https://api.github.com/repos/$REPO/contents/oldos-plus.patch?ref=main}"
SOURCE_URL="${SOURCE_URL:-https://codeload.github.com/zzanehip/The-OldOS-Project/tar.gz/$COMMIT}"
PROJECT="OldOS/OldOS.xcodeproj/project.pbxproj"

build() {
  xcodebuild build -project OldOS/OldOS.xcodeproj -scheme OldOS -configuration Release \
    -destination 'generic/platform=iOS' -derivedDataPath .check \
    -skipPackagePluginValidation -skipMacroValidation COMPILER_INDEX_STORE_ENABLE=NO \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" > build.log 2>&1 &
  local pid=$! began=$SECONDS part status=0
  while kill -0 "$pid" 2>/dev/null; do
    part="$(tail -c 20000 build.log 2>/dev/null | grep -oE "in target '[^']+'" | tail -1 | cut -d"'" -f2 || true)"
    printf '\r   working for %d min %02d s, now on: %-30.30s' $(((SECONDS-began)/60)) $(((SECONDS-began)%60)) "${part:-getting ready}"
    sleep 3
  done
  wait "$pid" || status=$?
  printf '\n'
  return "$status"
}

ios_missing() {
  grep -qE 'is not installed\. Please download|No available simulator runtimes' build.log
}

make_ipa() {
  local app
  app="$(find .check/Build/Products/Release-iphoneos -maxdepth 1 -name '*.app' | head -1)"
  [ -n "$app" ] || return 1
  rm -rf Payload OldOS-Plus.ipa
  mkdir Payload
  cp -R "$app" Payload/
  app="Payload/$(basename "$app")"
  # A placeholder signature, so the signing tool can see that OldOS wants the Wi-Fi name permission.
  if [ -d "$app/Frameworks" ]; then
    find "$app/Frameworks" -maxdepth 1 \( -name '*.framework' -o -name '*.dylib' \) -exec codesign --force --sign - {} \; >> build.log 2>&1
  fi
  codesign --force --sign - --entitlements OldOS/OldOS/OldOS.entitlements "$app" >> build.log 2>&1
  zip -qry OldOS-Plus.ipa Payload
  rm -rf Payload
}

main() {
  local xcode version team=""
  xcode="$(ls -d "${APPS:-/Applications}"/Xcode*.app 2>/dev/null | head -1 || true)"
  if [ -z "$xcode" ]; then
    echo "Xcode isn't installed yet. Get it from the Mac App Store, open it once, then run this again."
    exit 1
  fi
  case "$(xcode-select -p 2>/dev/null || true)" in
    *Xcode*.app*) ;;
    *) export DEVELOPER_DIR="$xcode/Contents/Developer" ;;
  esac
  if ! xcodebuild -version >/dev/null 2>&1 || ! xcodebuild -checkFirstLaunchStatus >/dev/null 2>&1; then
    echo "Open Xcode once and accept its terms. Then run this again."
    exit 1
  fi
  version="$(xcodebuild -version | head -1 | awk '{print $2}')"
  echo "Using Xcode $version on macOS $(sw_vers -productVersion) ($(uname -m))"

  if [ -e "$FOLDER" ] && [ ! -f "$FOLDER/oldos-plus.patch" ]; then
    echo "There's already something else at $FOLDER. Rename that folder, then run this again."
    exit 1
  fi
  mkdir -p "$FOLDER"
  cd "$FOLDER"
  # Keep the signing team you picked in Xcode last time.
  if [ -f "$PROJECT" ]; then
    team="$(grep -oE 'DEVELOPMENT_TEAM = [A-Z0-9]{10};' "$PROJECT" | awk '{print $3}' | tr -d ';' | head -1 || true)"
  fi

  if [ ! -f "source-$COMMIT.tar.gz" ]; then
    echo "Downloading OldOS (174 MB)..."
    curl -fL --retry 3 --progress-bar -o download.tmp "$SOURCE_URL"
    mv download.tmp "source-$COMMIT.tar.gz"
  fi
  tar xzf "source-$COMMIT.tar.gz" --strip-components 1

  curl -fsSL --retry 3 -H 'Accept: application/vnd.github.raw' -o oldos-plus.patch "$PATCH_URL"
  echo "Adding the new features (version $(cksum < oldos-plus.patch | cut -d' ' -f1))..."
  patch -p1 --batch < oldos-plus.patch >/dev/null
  APP_ID="$APP_ID" TEAM="$team" perl -pi -e 's/com\.zrc\.mbudgetbuddy/$ENV{APP_ID}/g; s/DEVELOPMENT_TEAM = \w+;/"DEVELOPMENT_TEAM = " . ($ENV{TEAM} || "\"\"") . ";"/ge' "$PROJECT"

  echo "Building. The part called OldOS is by far the slowest..."
  local ok=0
  build && ok=1
  if [ "$ok" = 0 ] && ios_missing; then
    # It may already be downloaded and only need switching on, for example after an interrupted install.
    echo "Looking for Xcode's iOS part..."
    xcrun simctl runtime scan-and-mount >/dev/null 2>&1 || true
    sleep 5
    build && ok=1
  fi
  if [ "$ok" = 0 ] && ios_missing; then
    echo "Downloading Xcode's iOS part now. It's several gigabytes..."
    if ! xcodebuild -downloadPlatform iOS 2>&1 | tee download.log; then
      echo
      if grep -q 'Duplicate of' download.log; then
        echo "Your Mac already has the iOS part but can't switch it on. Restart the Mac and run this again."
        echo "If you see this a second time, paste these lines to Claude:"
        xcrun simctl runtime list || true
      else
        echo "That download didn't work. In Xcode, open Settings > Components, click Get next to iOS, then run this again."
      fi
      exit 1
    fi
    echo "Building again..."
    build && ok=1
  fi

  if [ "$ok" = 0 ]; then
    echo
    echo "It didn't build yet. Copy everything between the lines and paste it to Claude:"
    echo "--------------------------------------------------"
    echo "Xcode $version, macOS $(sw_vers -productVersion), $(uname -m)"
    if grep -qE 'error:' build.log; then
      grep -E 'error:' build.log | sed "s#$FOLDER/##g" | sort -u | head -40
    else
      tail -15 build.log
    fi
    echo "--------------------------------------------------"
    exit 1
  fi

  make_ipa
  echo
  echo "It works. Your app is OldOS-Plus.ipa in the OldOS-Plus folder in your home folder."
  if [ "${version%%.*}" -ge 27 ]; then
    echo "Opening the project in Xcode, so you can install it from there."
    open OldOS/OldOS.xcodeproj
  else
    echo "This Xcode is older than iOS 27, so install the .ipa with Sideloadly instead of Xcode."
    open -R OldOS-Plus.ipa
  fi
}

# Nothing below may read the script itself when it arrives through a pipe.
main "$@" </dev/null
