# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

RipplerX is a cross-platform physically modeled synthesizer plugin (VST3/LV2/AU/Standalone) built with JUCE and C++17. It implements modal synthesis with dual resonators supporting 9+ acoustic models (String, Beam, Membrane, Plate, Tube, Bell, Djembe, etc.), up to 64 partials each. Version 1.5.18, by Tilr.

## Build Commands

```bash
# macOS (universal binary)
cmake -G "Unix Makefiles" -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES="x86_64;arm64" -S . -B ./build
cmake --build ./build --config Release

# Linux (needs libx11-dev libfreetype-dev libfontconfig1-dev libasound2-dev libxrandr-dev libxinerama-dev libxcursor-dev)
cmake -G "Unix Makefiles" -DCMAKE_BUILD_TYPE=Release -S . -B ./build
cmake --build ./build --config Release

# Debug build (any platform)
cmake -G "Unix Makefiles" -DCMAKE_BUILD_TYPE=Debug -S . -B ./build
cmake --build ./build --config Debug

# Disable standalone format
cmake ... -DBUILD_STANDALONE=OFF ...
```

Built plugins are copied to system plugin directories automatically (`COPY_PLUGIN_AFTER_BUILD`).

## Architecture

### Signal Flow (DSP)
`PluginProcessor` → `Voice` (up to 16 polyphonic) → `Mallet` + `Noise` excitation → `Resonator` A & B → output

- **Voice** (`src/dsp/Voice`): Manages a single note — holds two Resonators, a Mallet, and Noise generator. Handles MIDI, pitch bend, MTS tuning.
- **Resonator** (`src/dsp/Resonator`): Contains up to 64 `Partial` instances (modal synthesis) or a `Waveguide` (for tube models). Controlled by decay, damping, tone, hit position, inharmonicity.
- **Partial** (`src/dsp/Partial`): 2nd-order bandpass biquad filter representing a single mode/partial.
- **Waveguide** (`src/dsp/Waveguide`): Delay-line resonator for Open/Closed Tube models.
- **Models** (`src/dsp/Models`): Defines frequency ratios and decay profiles for each acoustic model.
- **Mallet** (`src/dsp/Mallet`): Excitation via impulse (filtered) or sample playback (14+ FLAC samples in `resources/samples/`).
- **Noise** (`src/dsp/Noise`): Filtered white noise with ADSR envelope.

### Coupling
Resonators A and B can be coupled in parallel (A+B) or serial (A→B, output of A excites B). Controlled by coupling mode, mix, and split frequency.

### UI
- **PluginEditor** (`src/PluginEditor`): Main UI (~1200 lines), lays out all controls. Uses `AudioProcessorValueTreeState` for parameter binding.
- Custom widgets in `src/ui/`: `Rotary` (knob), `Pitch` (pitch display), `Meter` (level meter), `TensionCtrl` (envelope curve shape), `CustomLookAndFeel`.
- Light/dark theme support.

### Parameter System
70+ parameters defined in `PluginProcessor.cpp` via `AudioProcessorValueTreeState`. Parameters include per-resonator controls, velocity mappings (-1 to +1), mallet settings, noise envelope, coupling, and global settings (pitch bend range, stereoizer, voice reuse).

### Dependencies
- **JUCE** — submodule at `libs/JUCE` (audio framework, plugin formats, UI)
- **MTS-ESP** — submodule at `libs/MTS-ESP` (microtuning support, built as static lib)
- No network access: `JUCE_USE_CURL=0`, `JUCE_WEB_BROWSER=0`

### Resources
- `resources/presets/` — ~30 preset files (`.ripx` format)
- `resources/samples/` — mallet excitation samples (FLAC)
- `resources/*.png` — UI icons (light/dark variants)

## No Tests

There is no test suite. Testing is manual (play the plugin) and via CI builds on all platforms.
