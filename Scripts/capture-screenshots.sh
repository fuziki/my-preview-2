#!/bin/bash
# App Store 風のスクリーンショットを readme-assets/screenshots/ に保存する。
# 使い方: Scripts/capture-screenshots.sh   （環境変数 DEVICE_NAME で機種を変更可。既定は iPhone 17 Pro）
set -euo pipefail

cd "$(dirname "$0")/.."

DEVICE_NAME="${DEVICE_NAME:-iPhone 17 Pro}"

# 利用可能な最新iOSランタイムから、指定機種のシミュレータを1台選ぶ
UDID=$(xcrun simctl list devices available | awk -v name="$DEVICE_NAME" '
	/^-- iOS / { version = $3; next }
	/^-- /     { version = ""; next }
	version != "" && index($0, "    " name " (") == 1 && match($0, /\([0-9A-F]+-[0-9A-F-]+\)/) {
		print version "|" substr($0, RSTART + 1, RLENGTH - 2)
	}' | sort -t'|' -k1,1 -Vr -s | head -1 | cut -d'|' -f2)

if [ -z "$UDID" ]; then
	echo "Simulator not found: $DEVICE_NAME" >&2
	exit 1
fi

echo "Capturing screenshots on: $DEVICE_NAME ($UDID)"
set -o pipefail
xcodebuild test \
	-project my-preview-2.xcodeproj \
	-scheme my-preview-2 \
	-destination "platform=iOS Simulator,id=$UDID" \
	-only-testing:my-preview-2Tests/StoreScreenshotTests \
	-testLanguage en -testRegion US
echo "Saved to readme-assets/screenshots/"
