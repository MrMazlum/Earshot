# receiver — the PC side

```
UDP :47811 → proto::parse → Reorder → Resampler → SpscRing → cpal callback → sound card
```

Three binaries, one engine. `engine.rs` does the receiving; the rest are front-ends over it.

| | |
|---|---|
| `earshot-tray` | **the one to use.** A tray icon: status, start/stop, virtual mic, start-at-login. Needs no terminal |
| `earshot-receiver` | the same thing in a terminal, with a stats line. `--help` for options; `--list-devices` to pick an output |
| `earshot-testsend` | a fake phone, so the PC half can be developed and debugged alone |

```bash
cargo run --release --bin earshot-receiver -- --buffer-ms 60
cargo run --release --bin earshot-testsend -- --loss 5 --jitter 25
```

To make other applications see the phone as a microphone (Linux):

```bash
cargo run --release --bin earshot-receiver -- --virtual-mic
```

Then pick **Earshot** in Discord's input list. The device is created on first use and left loaded
afterwards, so applications do not forget which input you chose; `--remove-virtual-mic` deletes it.

### Noise cleaning

```sh
cargo run --release --bin earshot-receiver -- --clean on     # the default
cargo run --release --bin earshot-receiver -- --clean off    # a local veto
```

**On by default**, because the phone has no cleaner of its own: it was removed on 2026-10-26, when a
keyboard was still audible through RNNoise. DeepFilterNet 3 is built in; it adds 20 ms and costs
about a thirtieth of real time.

`--clean off` is a veto and beats anything the phone asks for. Anything other than `on` or `off` is
read as a path to a model archive — the low-latency DeepFilterNet 3 is the one worth trying, since it
adds **no** delay and cleans a little less. It is not built in because it is 36 MB against this
one's 8.

⚠️ **DeepFilterNet 2 does not work here.** The pinned DeepFilterNet revision's `tract` aborts on a
reshape it has not implemented. The panic is caught, so pointing `--clean` at that archive says so
instead of killing the receiver.

Which of this is actually happening is reported to the phone on every reply, as two separate facts —
*could clean* and *is cleaning*. The phone draws those rather than drawing its own switch. See
`protocol/README.md`.

### The tray

```bash
cargo run --release --bin earshot-tray            # try it
cargo run --release --bin earshot-tray -- --install   # keep it: copies to ~/.local/bin, starts at login
```

`--install` copies the binary out of `target/` on purpose — a login item pointing into a build tree
breaks silently the first time anyone runs `cargo clean`. `--uninstall` removes the login item.

The tray defaults to `--virtual-mic`; that is the point of it. The toggle in its menu applies to the
session only — the login item remembers whatever was set when you ran `--install`.

⚠️ **GNOME shows no tray icons without the AppIndicator extension.** Ubuntu enables it by default,
so this works out of the box there; on stock GNOME the process runs and shows nothing.

`ksni` was chosen over `tray-icon`/`libappindicator` because it speaks StatusNotifierItem over D-Bus
in pure Rust: no `libayatana-appindicator3-dev`, no GTK, nothing to `apt install` before building.

**Windows has its own back-end**, `wintray.rs`, because `ksni` has none and every crate wrapping the
Win32 notification area brings a GUI event loop with it. It ships as `Earshot.exe`, built with the
`windows` subsystem so no console appears. Note what is *not* in it: none of the words, and none of
the icon. Those are in `trayui.rs`, `cable.rs` and `help.rs`, which compile and are tested on every
platform — that file cannot be tested on the machine this is developed on, so nothing with logic in
it is allowed to live there.

**macOS uses `tray-icon`**, over an AppKit run loop driven by `objc2`. Unlike the Win32 notification
area there is a maintained crate for the menu bar, so it is a dependency rather than hand-rolled
code — but the crate needs an event loop running on the main thread, so `bin/tray.rs` drives
`NSApplication` itself instead of pulling in `winit` for a program with no windows. The icon is
coloured rather than a template image, so the four states are told apart the same way they are on
Windows; the strings are still `trayui.rs`'s. When the virtual microphone is missing, the tray greys
in a *Get BlackHole* entry, the macOS shape of the Windows tray's cable help.

**Rust 1.96 is the minimum**, so install Rust with [rustup](https://rustup.rs): the `cargo` that
`apt install cargo` gives on Ubuntu 24.04 is 1.75 and stops with ``feature `edition2024` is
required``. The floor comes from the dependencies (the noise cleaner's inference engine pulls in
crates that need 1.85 and 1.96), not from Earshot's own code, and CI fails if a dependency ever
needs more than `rust-version` in `Cargo.toml` says.

## Files

| | |
|---|---|
| `proto.rs` | the wire format. Byte-identical to `app/android/.../Protocol.kt`, and `header_wire_bytes_are_frozen` is the test that keeps it that way. `parse` never panics — it reads packets from anyone on the LAN |
| `reorder.rs` | puts packets back in order, declares gaps, refuses to play a packet that arrived after its turn, and resyncs if the sender restarts |
| `clean.rs` | noise cleaning, with DeepFilterNet 3 built in. **Before the resampler, never after**: the model wants 48 kHz and the sound card's rate is whatever the sound card says |
| `wav.rs` | enough wav to write a recording and read it back. Walks the chunk list rather than assuming the audio starts at byte 44 |
| `resample.rs` | phone rate → sound-card rate, e.g. a 16 kHz mic into a 44.1 kHz card |
| `ring.rs` | the lock-free handoff to the audio callback. Its fill level *is* the buffering latency |
| `audio.rs` | cpal output. Everything in the callback is allocation- and lock-free |
| `virtualmic.rs` | the device Discord sees. Linux creates it (PipeWire null sink + remapped source); Windows cannot, and borrows one |
| `cable.rs` | Windows only: which virtual cables are recognised, and the guided path when none is installed — detect, explain, open the vendor's page, wait for the cable to appear, carry on |
| `blackhole.rs` | macOS only: the same for BlackHole, whose two ends share **one** name, unlike a Windows cable |
| `engine.rs` | the receive loop, headless. Owns the thread and publishes `Status`; both front-ends read it. **Behaviour changes belong here**, not in a front-end. Also picks the address to show the phone — see below |
| `autostart.rs` | the login item: `~/.config/autostart` on Linux, a registry value on Windows, `~/Library/LaunchAgents` on macOS |
| `main.rs` | terminal front-end: the banner and the once-a-second stats line |
| `bin/tray.rs` | tray front-end: icon, menu, tooltip |
| `bin/record.rs` | **dev tool.** Writes what the phone sends to a wav and plays nothing, so audio can be captured on a machine with no sound card |
| `bin/clean.rs` | **dev tool.** Runs one recording through every cleaner, with each one's delay, speed and level change, so they are compared by ear rather than by claim |

## Rules that are not negotiable here

- **Nothing blocks the audio callback.** No locks, no allocation, no logging, no I/O. To get data
  to it, push it through `SpscRing`
- **Late is worse than missing.** A packet that arrives after its slot is dropped, never played
- **Every buffer states its cost in milliseconds.** 150 ms mouth-to-ear is a hard cap
- **Never offer the phone an address it cannot reach.** "Which IP do I type?" is answered by
  enumerating interfaces, *not* by asking the kernel which route reaches 8.8.8.8. With a VPN up
  (Cloudflare WARP, Tailscale) the default route leaves through a `/32` tunnel that no phone on the
  Wi-Fi can talk to, and the receiver used to print exactly that. `is_lan_candidate` in `engine.rs`
  is the rule, and its tests name the cases

The wire format is specified in [`../protocol/README.md`](../protocol/README.md); the rules every
change here has to obey are in [`../CONTRIBUTING.md`](../CONTRIBUTING.md).

## On Windows

There is no cross-compiler here, so **CI is the only thing that compiles this target** — read the
Windows-gated code as if it will not be tested, because locally it is not. Two things follow from
that:

- **Everything printed to a terminal is plain ASCII.** A Windows console is not reliably UTF-8; on a
  Turkish or Western-European code page an em dash or an ellipsis becomes mojibake, and that text is
  the first thing a Windows user reads. Doc comments can have whatever typography they like
- **`windows/earshot.bat`** is what ships in the zip and is what a user double-clicks. The bare
  `.exe` from Explorer would play to the speakers, because `--virtual-mic` is not the default

`cable.rs` covers the missing-cable case; `main.rs` covers the two silent failures — a console window
that closes before an error can be read, and inbound UDP dropped by the firewall, which from here is
indistinguishable from a phone that is not sending.

## On macOS

macOS is built and tested in CI (`receiver (macos)`) and by hand on a Mac, so unlike the Windows
target its gated code is not written blind. Two things are still worth knowing:

- **Start at login** is a LaunchAgent in `~/Library/LaunchAgents`, written by `--install` or by the
  menu bar's **Start at login** tick. There is no first-run login item, unlike Windows — see the note
  at the top of `autostart.rs` for why
- **The virtual microphone is BlackHole.** macOS cannot let a user program invent an audio endpoint,
  so `--virtual-mic` looks for BlackHole and plays into it; see `blackhole.rs`. The device Earshot
  opens and the device the user picks in Discord are **the same name** — BlackHole is a loopback, not
  a two-ended cable. Missing it is reported the same guided way a missing VB-Cable is on Windows
- **The tray is `tray-icon` over an AppKit run loop**, described above. It needs a graphical session,
  so it will not run over SSH without one

## Not here yet

- **A cleaning toggle in the tray menu.** `--clean` works and the phone's switch works; the tray has
  no tick for it yet, because it was written on a machine with no graphical session and an unseen
  menu is not a shipped menu.
- **A signed, notarized macOS build.** The release is ad-hoc signed (`codesign --sign -`) so
  Gatekeeper can be told to open it, but it is not notarized — that needs an Apple Developer account.
  `xattr -dr com.apple.quarantine Earshot.app` is the workaround, and the README says so

The PC → phone direction, discovery and encryption.
