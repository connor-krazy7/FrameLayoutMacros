SIMULATOR ?= iPhone 17
PLATFORM_IOS = iOS Simulator,id=$(call udid_for,$(SIMULATOR))

default: test

# Two destinations, and neither covers the other: the plugin is a host tool so the expansion snapshots
# only build for macOS, while anything importing FrameLayout only builds for iOS.
test: test-expansion test-compilation

# Snapshots of the emitted source. These cannot catch a rename in FrameLayout — see the suite.
test-expansion:
	swift test

# Type-checks an expansion against FrameLayout. This is what catches drift.
test-compilation:
	xcodebuild test \
		-scheme FrameLayoutMacros-Package \
		-destination platform="$(PLATFORM_IOS)"

build-plugin:
	swift build --target FrameLayoutMacrosPlugin

# A scratch space with the macros applied. Stands its own protocol up, since an executable builds for
# the host and FrameLayout is iOS-only — it exercises the generator, not the integration.
run-background:
	swift run Background

.PHONY: default test test-expansion test-compilation build-plugin run-background

define udid_for
$(shell xcrun simctl list --json devices available | jq -r '[.devices[][] | select(.name == "$(1)")] | last.udid')
endef
