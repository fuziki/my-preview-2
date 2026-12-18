SHELL := /bin/bash

.PHONY: test coverage build-device screenshots

MODULES_DIR := Modules
COVERAGE_RESULT_REL := .build/coverage.xcresult
COVERAGE_RESULT := $(MODULES_DIR)/$(COVERAGE_RESULT_REL)

## 利用可能な最新iOSランタイムのiPhoneシミュレータを1台選ぶ（出力: "名前|UDID"）。
## 名前だけでは、古いOSのみ存在する機種が選ばれて宛先を解決できないことがあるため、
## 最新ランタイムを優先し、同一ランタイム内では一覧の先頭を使う。
PICK_SIMULATOR := xcrun simctl list devices available | awk ' \
	/^-- iOS / { version = $$3; next } \
	/^-- /     { version = ""; next } \
	version != "" && /iPhone/ && match($$0, /\([0-9A-F]+-[0-9A-F-]+\)/) { \
		name = substr($$0, 1, RSTART - 1); \
		sub(/^[ \t]+/, "", name); sub(/[ \t]+$$/, "", name); \
		print version "|" name "|" substr($$0, RSTART + 1, RLENGTH - 2) \
	}' | sort -t'|' -k1,1 -Vr -s | head -1 | cut -d'|' -f2,3

## FileBrowserTests・PhotoViewerTestsをシミュレータ上で実行する
test:
	@PICKED=$$($(PICK_SIMULATOR)); \
	if [ -z "$$PICKED" ]; then echo "No available iPhone simulator found"; exit 1; fi; \
	echo "Running FileBrowserTests and PhotoViewerTests on simulator: $${PICKED%%|*}"; \
	set -o pipefail && cd $(MODULES_DIR) && xcodebuild test \
		-scheme Modules-Package \
		-destination "platform=iOS Simulator,id=$${PICKED##*|}"

## ViewModel・Serviceのテストカバレッジを計測する（ViewModels/Servicesディレクトリ配下のみ）
coverage:
	@rm -rf $(COVERAGE_RESULT)
	@mkdir -p $(MODULES_DIR)/.build
	@PICKED=$$($(PICK_SIMULATOR)); \
	if [ -z "$$PICKED" ]; then echo "No available iPhone simulator found"; exit 1; fi; \
	echo "Measuring coverage on simulator: $${PICKED%%|*}"; \
	set -o pipefail && cd $(MODULES_DIR) && xcodebuild test \
		-scheme Modules-Package \
		-destination "platform=iOS Simulator,id=$${PICKED##*|}" \
		-enableCodeCoverage YES \
		-resultBundlePath $(COVERAGE_RESULT_REL)
	@echo ""
	@echo "=== ViewModel / Service coverage ==="
	@xcrun xccov view --report --json $(COVERAGE_RESULT) | swift Scripts/PrintCoverage.swift

## 実機（iOS device）向けにアプリがビルドできるかを署名なしでチェックする
build-device:
	@if [ ! -f Config/Local.xcconfig ]; then \
		echo "Config/Local.xcconfig not found; generating an unsigned placeholder for this check"; \
		printf 'DEVELOPMENT_TEAM =\nPRODUCT_BUNDLE_IDENTIFIER = fuziki.my-preview-2.devicecheck\n' > Config/Local.xcconfig; \
	fi
	set -o pipefail && xcodebuild build \
		-project my-preview-2.xcodeproj \
		-scheme my-preview-2 \
		-destination 'generic/platform=iOS' \
		-configuration Debug \
		CODE_SIGNING_ALLOWED=NO \
		CODE_SIGNING_REQUIRED=NO \
		CODE_SIGN_IDENTITY=""

## README用のApp Store風スクリーンショットをシミュレータで撮影し、readme-assets/screenshots/ へ保存する
screenshots:
	@Scripts/capture-screenshots.sh
