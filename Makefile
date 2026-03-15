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
        debug release all clean clean-debug clean-release

debug-standalone: $(BUILD_DEBUG)/Makefile
	cmake --build $(BUILD_DEBUG) --target $(PROJECT)_Standalone

debug-au: $(BUILD_DEBUG)/Makefile
	cmake --build $(BUILD_DEBUG) --target $(PROJECT)_AU

debug: $(BUILD_DEBUG)/Makefile
	cmake --build $(BUILD_DEBUG)

release-standalone: $(BUILD_RELEASE)/Makefile
	cmake --build $(BUILD_RELEASE) --target $(PROJECT)_Standalone

release-au: $(BUILD_RELEASE)/Makefile
	cmake --build $(BUILD_RELEASE) --target $(PROJECT)_AU

release: $(BUILD_RELEASE)/Makefile
	cmake --build $(BUILD_RELEASE)

all: release

clean-debug:
	rm -rf $(BUILD_DEBUG)

clean-release:
	rm -rf $(BUILD_RELEASE)

clean: clean-debug clean-release
