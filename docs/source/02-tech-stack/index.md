# Tech Stack Selection Guide

A practical guide for choosing technologies across **Qing Audio** development — covering publicly released software (`QQ Manager`, `QQ Host`, `QQ ChainScope`, `QQ Super Compression Series`, `QQ Lyric Cue`, `Qing Access`) and the **QQ-Daddy** distribution rework.

## 1. Desktop & Management UI

| Need | Recommended Stack | Rationale |
| --- | --- | --- |
| Cross-platform installer/catalog client | **Qt 6 / C++** (`Qing Access`) | Native performance, small binary, dark/light theme support, CLI automation, no Python runtime needed. |
| Zero-dependency local setup / feature manager | **Python 3 stdlib HTTP server + static HTML/JS** | Runs on any system Python (`3.9+` to `3.15+`) without Tk ABI bugs, wheels, or CDNs. Strict `127.0.0.1` binding + CSRF token. |
| Native macOS/Windows product manager | **Native / Swift / C#** (`QQ Manager`) | Direct OS installer integration (`.pkg` / `.dmg` / Windows setup) and independent update checks for app vs stem assets. |

**Rule of thumb:** Never couple a *downloader, updater, or feature manager* to the heavy ML/GUI runtime it installs.

## 2. Audio Plug-ins & Real-Time DSP

| Scope | Stack Choice | Key Trade-offs |
| --- | --- | --- |
| Dynamics, metering, analysis, hosting (`QQ Host`, `QQ ChainScope`, `QQ Super Compression Series`, `QQ Lyric Cue`) | **Native C++ (VST3 / AU + standalone)** | Deterministic low-latency audio thread; no garbage collector or interpreter overhead. |
| Local companion UI (e.g., singer display / LAN phone view in `QQ Lyric Cue`) | **Embedded local web view / LAN HTTP** | Zero extra install for performers; works across phones and tablets on local Wi-Fi. |
| Project / session inspection (offline) | **Stdlib XML / structured parsers** | Safe, read-only inspection without loading a full DAW or native SDK. |

## 3. Packaging, Architecture Split & Large Assets

Lessons from the **QQ-Daddy** distribution rework:

1. **Split volatile vs persistent payloads:** Keep app binaries and UI in the volatile repo, and externalize multi-GB ML weights, stem runtimes, and GPU packs into versioned persistent repositories.
2. **Split `arm64` and `x86_64` installers:** Shipping separate per-arch archives avoids doubling native runtime binaries and cuts downloads substantially (~18–20% even before removing shared weights; ~50% for runtime binaries alone).
3. **Prefer netinstall + opt-in mirrors:** Download Python and wheels from official upstreams (with an explicit `--cn` option for Tsinghua TUNA PyPI, Python build mirror, and `hf-mirror.com`), while keeping **mandatory fail-closed SHA-256 verification** on every downloaded asset.
4. **Match installer format to the updater:** Keep release archive layouts consistent (e.g., `zip` + `.app` for no-sudo auto-installers, `.pkg` / `.dmg` for system-wide installers).

## 4. Python ML & Hot-Swappable Pitch/Audio Backends

Newer Python releases (such as `3.15`) frequently lack prebuilt wheels for older ML packages (notably `onnxruntime`, `python-rtmidi`, and `diffq`). Instead of pinning the entire application to one runtime:

| Approach | Mode | Deps / Runtime | Best For | Python `3.15+` Status |
| --- | --- | --- | --- | --- |
| **Basic Pitch ONNX** (`nmp.onnx`) | Polyphonic + bends | `onnxruntime` | Tiny offline audio-to-MIDI model (`0.22 MiB`) | Run in isolated `cp311` subprocess |
| **`librosa.pyin`** | Monophonic F0 | `librosa`, `numpy`, `scipy` | Zero-model pure DSP fallback | Wheels available |
| **`torchcrepe` / `RMVPE` / `FCPE`** | Monophonic F0 | `torch`, `torchaudio` | Smooth vocal / solo tracking | Wheels available (newer `torch`) |
| **CoreML CLI (Swift / ANE)** | Polyphonic / F0 | Native `.mlpackage` binary | Fast Apple Silicon on-device inference | Zero Python ML dependency |
| **MT3 / YourMT3+** | Multi-instrument | Heavy transformer (`torch`) | Full mixes / complex polyphony | Optional GPU / subprocess pack |

**Design pattern:** Define a single normalized note-event JSON contract (`pitch_midi`, `start_sec`, `end_sec`, `velocity`, `confidence`, optional `pitch_bend[]`) and invoke heavy or older-ABI engines as **replaceable subprocesses or CLI helpers**.

## 5. CI Runners & Release Delivery

| Workload | Runner Choice | Notes |
| --- | --- | --- |
| Docs (Sphinx/Furo), index validation, pure-Python tests | **`ubuntu-latest`** | Fast, free, reproducible. |
| Native macOS `arm64` builds & tests | **Self-hosted macOS ARM64** | Uses local Apple Silicon toolchain; avoid artifact-quota uploads by publishing directly to rolling/versioned public release repos. |
| Legacy `x86_64` macOS slices | **Rosetta / dedicated `x86_64` runner** | Keep architecture-specific workflows isolated; fail cleanly when cross-compile SDK slices are absent. |
| Public distribution | **Separate public `*-Release` repo** | Keeps private source repos isolated from public downloads; store cross-repo upload tokens strictly as GitHub Actions secrets. |

## 6. Quick Decision Matrix

- Need **real-time audio thread safety**? → **Native C++** (VST3/AU).
- Need **small cross-platform GUI with no Python**? → **Qt 6 / C++**.
- Need **setup/feature manager that never breaks on Python upgrades**? → **Python stdlib localhost web UI**.
- Need **AI/ML inference with fragile wheels**? → **Optional subprocess / native CLI behind a JSON contract**.
- Need **fast downloads in China and globally**? → **Official upstreams by default + opt-in mirror flags + mandatory SHA-256 checks**.
