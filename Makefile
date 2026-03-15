# RipplerX Build Makefile
# Wraps CMake for convenient debug/release builds of individual plugin formats.

PROJECT := RipplerX
CMAKE_GENERATOR := Unix Makefiles

# macOS universal binary by default; override with: make ARCH=arm64
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
  ARCH ?= x86_64;arm64
  CMAKE_EXTRA := -DCMAKE_OSX_ARCHITECTURES="$(ARCH)"
endif

# Directories
BUILD_DEBUG   := build/debug
BUILD_RELEASE := build/release

# --- Configure targets (run cmake) ---

$(BUILD_DEBUG)/Makefile:
	cmake -G "$(CMAKE_GENERATOR)" -DCMAKE_BUILD_TYPE=Debug $(CMAKE_EXTRA) -S . -B $(BUILD_DEBUG)

$(BUILD_RELEASE)/Makefile:
	cmake -G "$(CMAKE_GENERATOR)" -DCMAKE_BUILD_TYPE=Release $(CMAKE_EXTRA) -S . -B $(BUILD_RELEASE)

# --- Build targets ---

.PHONY: debug-standalone debug-au release-standalone release-au \
        debug release all clean clean-debug clean-release \
	open-debug-standalone ods open-release-standalone ors

debug-standalone ds: $(BUILD_DEBUG)/Makefile
	cmake --build $(BUILD_DEBUG) --target $(PROJECT)_Standalone

debug-standalone-open dso: debug-standalone
	open build/debug/RipplerX_artefacts/Debug/Standalone/RipplerX.app

debug-au dau: $(BUILD_DEBUG)/Makefile
	cmake --build $(BUILD_DEBUG) --target $(PROJECT)_AU

debug d: $(BUILD_DEBUG)/Makefile
	cmake --build $(BUILD_DEBUG)

release-standalone rs: $(BUILD_RELEASE)/Makefile
	cmake --build $(BUILD_RELEASE) --target $(PROJECT)_Standalone

release-standalone rso: release-standalone
	open build/release/RipplerX_artefacts/Release/Standalone/RipplerX.app

release-au rau: $(BUILD_RELEASE)/Makefile
	cmake --build $(BUILD_RELEASE) --target $(PROJECT)_AU

release r: $(BUILD_RELEASE)/Makefile
	cmake --build $(BUILD_RELEASE)

all: release

clean-debug cd:
	rm -rf $(BUILD_DEBUG)

clean-release cr:
	rm -rf $(BUILD_RELEASE)

clean c: clean-debug clean-release
