#!/bin/zsh
set -eu
cd "${0:A:h}"
if [[ -d /Applications/Xcode.app/Contents/Developer ]]; then
 export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
if ! xcrun --find simctl >/dev/null 2>&1; then
 echo "Brakuje pełnego Xcode. Zainstaluj go w Aplikacjach i otwórz pierwszy raz."
 exit 1
fi
device=$(xcrun simctl list devices available -j | /usr/bin/python3 -c '
import sys,json
groups=json.load(sys.stdin)["devices"]
for r in sorted((k for k in groups if ".iOS-" in k),key=lambda k:tuple(map(int,k.split(".iOS-")[1].split("-"))),reverse=True):
 for d in groups[r]:
  if d.get("deviceTypeIdentifier","").endswith(".iPhone-16-Pro-Max") or d["name"]=="iPhone 16 Pro Max":
   print(d["udid"])
   sys.exit()
')
if [[ -z "$device" ]]; then
 echo "W Xcode pobierz symulator iOS w Settings → Components i dodaj iPhone 16 Pro Max w Window → Devices and Simulators."
 exit 2
fi
out="$HOME/Library/Developer/Xcode/DerivedData/DannyAscendSimulator"
xcodebuild -project Ascend.xcodeproj -scheme Ascend -configuration Debug -destination "platform=iOS Simulator,id=$device" -derivedDataPath "$out" build
app="$out/Build/Products/Debug-iphonesimulator/Ascend.app"
test -d "$app/PlugIns/AscendWidgets.appex"
xcrun simctl bootstatus "$device" -b
if [[ -d "$DEVELOPER_DIR/../Applications/DeviceHub.app" ]]; then
 open "$DEVELOPER_DIR/../Applications/DeviceHub.app"
else
 open -a Simulator --args -CurrentDeviceUDID "$device"
fi
xcrun simctl install "$device" "$app"
xcrun simctl launch "$device" pl.danny.ascending947
