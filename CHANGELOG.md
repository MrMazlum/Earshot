# Changelog

Notable changes, newest first. Releases before 0.2.0 are on the
[releases page](https://github.com/MrMazlum/Earshot/releases); this file starts where it was
started.

## 1.1.1

### Added

- **`earshot-receiver --version`** prints the version and exits, contributed by
  [Jay](https://github.com/jay23606) ([#15](https://github.com/MrMazlum/Earshot/pull/15))
- **The one-line Linux installer checks what it downloaded** against the release's
  `SHA256SUMS.txt` before installing, and refuses on a mismatch, contributed by
  [Jay](https://github.com/jay23606) ([#24](https://github.com/MrMazlum/Earshot/pull/24)).
  A release published without that file still installs, with a warning that it could not be checked

### Fixed

- **The Linux download runs on normal Linux systems again.** The one in 1.1.0 only started on
  brand-new systems; on Ubuntu 24.04, Pop!_OS 22.04 and older it stopped right away with
  ``GLIBC_2.43 not found``. It now runs on Ubuntu 22.04, Debian 12, Fedora 36 and anything newer,
  and the build refuses to ship a download that would not start on them
- **The `.deb`, `.rpm` and `.AppImage` files are on the release page**, as the README already said
- **Building from source names the Rust it really needs: 1.96.** The docs and `Cargo.toml` still said
  1.75, which has not been able to build Earshot since the noise cleaner moved to a patched inference
  engine; it failed with ``feature `edition2024` is required``. CI now checks the number

## 1.1.0

### Added

- **macOS support, contributed by [Uluhan Şimşek](https://github.com/uluhansmsk)** ([#1](https://github.com/MrMazlum/Earshot/pull/1)).
  The receiver builds, tests and ships on macOS, and now does what the other two
  platforms do: plays the phone through the sound card, into a **BlackHole** virtual microphone so
  Discord and Zoom see it as an input, sits in the **menu bar** as a tray icon, and can **start at
  login** (a LaunchAgent in `~/Library/LaunchAgents`). The audio core — cpal over CoreAudio, libopus,
  DeepFilterNet 3 — needed no changes at all; what was missing was the platform glue around it
- **`blackhole.rs`**, the macOS counterpart of `cable.rs`: detecting BlackHole, and the guided path to
  installing it when it is not there. BlackHole is a **loopback**, so unlike a Windows cable the
  device Earshot plays into and the device the user picks in Discord are **the same name**,
  `BlackHole 2ch`
- A *Get BlackHole* entry in the tray, enabled only when it is actually missing

### Changed

- `help.rs` knows three platforms rather than two (`Os::{Windows, Linux, Macos}`), so the "nothing is
  arriving" advice is no longer the Linux `ufw` text on a Mac
- The tray's copy about speakers is no longer Windows-only wording; macOS says the same thing about
  BlackHole that Windows says about VB-Cable

### Notes

- macOS releases are **ad-hoc signed, not notarized** — Gatekeeper needs a nudge the first time, and
  the README says how
- The macOS download is a **universal** binary — Apple silicon and Intel in one file, `lipo`ed from
  two builds, so there is one download rather than one per Mac
- **macOS does not add itself to your login items.** Ticking *Start at login* in the menu bar (or
  running `--install`) does that, and nothing else. Windows remains the one platform that installs
  itself on the first run, because its build is a bare `.exe` with nowhere to ask the question; that
  exception is now written down in `autostart.rs` rather than left implicit
- New dependencies, all GPL-3.0-compatible: `tray-icon` (MIT OR Apache-2.0) for the menu bar, and
  `objc2`, `objc2-app-kit`, `objc2-foundation` (MIT) to drive the AppKit run loop it requires.
  They are macOS-only, so nothing changes for Linux or Windows builds
- **macOS latency is unchanged.** The virtual microphone uses the same cpal output path as the
  speakers, so it adds no buffering of its own; the tray and the login item add none at all

## 1.0.0

Feature-complete. Earshot does one thing — your phone's microphone, on your PC — and it now does
it well enough that nothing further is planned. Changes from here are fixes.

### Fixed

- 🔴 **"Live" no longer claims more than it knows.** A receiver replies to any packet it can
  *parse*, including audio it then throws away — which is exactly what a pre-Opus receiver does
  with an Opus stream. The phone showed LIVE through entirely silent sessions.

  The reply already says how much audio the PC is holding. A receiver that is playing has
  something in its jitter buffer; one that drops every frame reports zero for ever while packets
  pour in. After about five seconds of talking with nothing held, the phone now says **not
  playing**, in words, with what to do about it — and refuses to collapse to the quiet screen so
  the explanation cannot be missed.

### Changed

- **Hiding the detail and coming back is a transition, not a cut.** The crossfade existed but only
  spanned the quiet screen's own two states; the panel was built in a different branch, so moving
  between them was an instant swap. One switcher now spans both — 340 ms, fade and a 4% settle.
- **The live screen shows the delay** — `pc holds 61 ms` — in the panel's monospace, so the figure
  does not jitter as it changes and the two screens read as one app. Shown only once the PC has
  answered: before that it would be a number nobody measured.
- **The network row folds**, like the others. On a good day it says the same thing every time and
  does not need the height. Trouble forces it open and takes the fold away, because a row that can
  hide a problem will.
- **The VPN-with-PC-on-the-same-Wi-Fi line is four lines shorter.** That is the ordinary state for
  anyone running a tailnet, so it is not news: *"vpn on, pc on this wi-fi — this phone is x.x.x.x.
  usually fine."*
- The README said the return direction was *planned*. It is not planned: Earshot is a microphone
  and only a microphone, and sending the call's audio back to the phone is a different program
  with a different latency budget. Said plainly rather than left as an implied promise.

## 0.2.0

**Noise cleaning moves from the phone to the PC.**

The phone carried RNNoise from 0.1.7. It was listened to properly for the first time and it was not
enough — a keyboard and mouse clicks still came through. That is not a bug in the build: RNNoise is
a 2017 model trained on *steady* noise, and a key press is a transient, which is the one thing it
was never good at.

The PC has the processor for a much stronger model, so that is where this happens now.

### Added

- **Noise cleaning in the receiver**, with DeepFilterNet 3 built in and **on by default**. Measured
  on a 48 kHz stream: 20 ms of added delay, about 1/30th of real time, roughly 8 dB off the noise.
- `--clean on|off|<model file>`, plus `--atten <dB>` and `--post-filter`. A model file may be any
  DeepFilterNet archive — the low-latency DeepFilterNet 3 adds *no* delay and cleans a little less.
  It is not bundled because it is 36 MB against the built-in model's 8.
- **A switch on the phone**, on by default, which works **mid-session**: the wish travels on every
  packet, so nothing restarts and nothing has to be acknowledged.
- The phone shows **what the PC reports**, not what its own switch wishes for. Against a receiver
  that cannot clean it says so.
- Two flag bits in each direction in the wire format, documented in
  [`protocol/README.md`](protocol/README.md). No new packet type and no protocol version bump.
- `earshot-record` and `earshot-clean`, development tools: capture what the phone sends to a wav
  without playing it, and run one recording through every cleaner with each one's delay, speed and
  level change. Neither ships in a release.

### Removed

- **RNNoise, from the phone** — the third audio choice, the JNI, the CMake fetch, the trained
  weights and the ARM header shim. The Android release is about 17 MB smaller as a result.
  *Voice call* still cleans, because that is Android's own capture chain and not RNNoise.
- **DeepFilterNet 2 as an option.** The pinned DeepFilterNet revision's `tract` aborts on a reshape
  it has not implemented, so that model cannot run at all. Dropping it took 8.6 MB off the receiver
  binary. A model archive that cannot run is now reported instead of aborting the process.

### Fixed

- `earshot-testsend --opus` had never sent more than one frame. The sample loop wrote raw PCM into
  the packet buffer at fixed offsets while the Opus path truncated that buffer to the compressed
  length, so the second frame indexed past the end and panicked. Broken since Opus landed.
- The microphone row on the phone was locked shut while a session ran, which made the one live
  control unreachable exactly when it was wanted.

### Notes

- Cleaning runs **before** resampling and only at 48 kHz. The models want that rate and a sound
  card's rate is whatever the sound card says; a stream at any other rate is passed through
  untouched rather than resampled into a model and back out.
- `--clean off` on the receiver is a veto and beats anything the phone asks for.
- The receiver's version had drifted to 0.1.7 while the app was at 0.1.8. Both are 0.2.0 from here.
- The tray menu has no cleaning toggle yet; the command-line flag and the phone's switch both work.
