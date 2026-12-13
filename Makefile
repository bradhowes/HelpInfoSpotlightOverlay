PLATFORM_IOS = iOS Simulator,name=iPhone 17e
IOS_SIM = 4DF1AA75-A2F8-4E1A-AF15-154F8671CBBC
PLATFORM_MACOS = macOS
SCHEME = HelpInfoSpotlightOverlayTestApp
XCCOV = xcrun xccov view --report --only-targets
COV = $(PWD)/coverage
COV_IOS = $(COV)/iOS
COV_MACOS = $(COV)/macOS
WORKSPACE = $(PWD)/.workspace
BUILD_FLAGS = -project HelpInfoSpotlightOverlay/HelpInfoSpotlightOverlay.xcodeproj \
	      -skipMacroValidation \
	      -skipPackagePluginValidation \
	      -enableCodeCoverage YES \
	      -collect-test-diagnostics never \
	      -scheme $(SCHEME) \
	      -clonedSourcePackagesDirPath "$(WORKSPACE)"

# We *only* want xcbeautify when not running on Github so that we have the full log there.
ifeq ($(GITHUB_ENV),)
XCB = | xcbeautify --renderer github-actions
endif

default: report

report: percentage-iOS
	@if [[ -n "$$GITHUB_ENV" ]]; then \
          echo "PERCENTAGE=$$(< $(COV_IOS)/percentage.txt)" >> $$GITHUB_ENV; \
	fi

percentage-iOS: coverage-iOS
	awk '/ HelpInfoSpotlightOverlay / { print $$4 }' $(COV_IOS)/coverage.txt > $(COV_IOS)/percentage.txt
	@test -s $(COV_IOS)/percentage.txt || { echo "HelpInfoSpotlightOverlay missing from iOS coverage report"; exit 1; }
	echo "iOS Coverage Pct:"
	cat $(COV_IOS)/percentage.txt

percentage-macOS: coverage-macOS
	awk '/ HelpInfoSpotlightOverlay / { print $$4 }' $(COV_MACOS)/coverage.txt > $(COV_MACOS)/percentage.txt
	@test -s $(COV_MACOS)/percentage.txt || { echo "HelpInfoSpotlightOverlay missing from macOS coverage report"; exit 1; }
	echo "macOS Coverage Pct:"
	cat $(COV_MACOS)/percentage.txt

coverage-iOS: test-iOS
	$(XCCOV) $(COV_IOS)/TestResults.xcresult > $(COV_IOS)/coverage.txt
	echo "iOS Coverage:"
	cat $(COV_IOS)/coverage.txt

coverage-macOS: test-macOS
	$(XCCOV) $(COV_MACOS)/TestResults.xcresult > $(COV_MACOS)/coverage.txt
	echo "macOS Coverage:"
	cat $(COV_MACOS)/coverage.txt

test-iOS:
	-rm -rf "$(PWD)/.DerivedData-iOS" "$(COV_IOS)"
	-mkdir -p "$(COV_IOS)"
	USE_UNSAFE_FLAGS="1" set -o pipefail && xcodebuild test \
		$(BUILD_FLAGS) \
		-derivedDataPath "$(PWD)/.DerivedData-iOS" \
		-destination platform="$(PLATFORM_IOS)" \
		-resultBundlePath $(COV_IOS)/TestResults.xcresult \
		$(XCB)

test-macOS:
	-rm -rf "$(PWD)/.DerivedData-macOS" "$(COV_MACOS)"
	-mkdir -p "$(COV_MACOS)"
	USE_UNSAFE_FLAGS="1" set -o pipefail && xcodebuild test \
		$(BUILD_FLAGS) \
		-derivedDataPath "$(PWD)/.DerivedData-macOS" \
		-destination platform="$(PLATFORM_MACOS)" \
		-resultBundlePath $(COV_MACOS)/TestResults.xcresult \
		$(XCB)

.PHONY: report test-iOS test-macOS coverage-iOS coverage-macOS coverage-iOS percentage-macOS percentage-iOS

clean:
	-rm -rf $(PWD)/.DerivedData-macOS $(PWD)/.DerivedData-iOS coverage
