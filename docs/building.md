# Building Earshot from source

Back to the [README](../README.md). The receiver's own notes, including the Rust version it needs and the rules for the audio thread, are in [receiver/README.md](../receiver/README.md).

The receiver needs **Rust** and, to build libopus from source, **CMake**. On macOS that is
`brew install cmake`; on Debian/Ubuntu, `sudo apt install cmake libasound2-dev`. The phone app
needs Flutter.

```bash
# terminal 1 — the PC side. Prints the address the phone will find it at.
cd receiver && cargo run --release --bin earshot-receiver

# terminal 2 — a fake phone, so you can hear it working right now
cargo run --release --bin earshot-testsend -- --seconds 10
```

A 440 Hz tone should come out of your speakers, and the receiver should print a line a second saying
how much is buffered and how much was lost. To watch it cope with a bad network:

```bash
cargo run --release --bin earshot-testsend -- --loss 5 --jitter 25
```

With a real phone: `cd app && flutter build apk --release`, install it, tap the PC in the list, press
Start.

<details>
<summary><b>As an actual microphone, and without a terminal</b></summary>

```bash
cargo run --release --bin earshot-receiver -- --virtual-mic
```

**Earshot** now appears in Discord's, OBS's and Zoom's input list. Nothing comes out of the speakers
in this mode — the audio goes to the virtual device instead. It stays until you reboot or run
`--remove-virtual-mic`, so applications keep remembering your choice.

```bash
cargo run --release --bin earshot-tray -- --install
```

Puts a microphone icon in the system tray and starts it at every login. Click it for this machine's
address, whether the phone is connected, and a start/stop switch. The icon changes when audio is
arriving. `--uninstall` removes the login item.

On Windows the same binary ships as `Earshot.exe` and does this by itself: the first time it runs it
copies itself into `%LOCALAPPDATA%\Earshot` and adds a `HKCU\...\Run` entry, the way Discord and
Spotify do. First run only — untick "Start at login" in the menu and it stays unticked.

On Linux and on macOS nothing is added until you ask: run `--install`, or tick **Start at login** in
the menu bar icon. Windows assumes, because it is the one platform where the user launches a bare
binary with no terminal in which to pass a flag; macOS and Linux have somewhere to put the question,
so they ask it instead of answering it for you.

On GNOME this needs the AppIndicator extension — Ubuntu turns it on by default.

</details>

<details>
<summary><b>On Windows, from a terminal</b></summary>

```
earshot-receiver.exe --virtual-mic
```

`--list-devices` prints what it can play into, and `--device "<name>"` points it at a cable Earshot
doesn't recognise by name.

</details>

## Layout

| Folder | What's there |
|---|---|
| `app/` | the Android app — Flutter UI, Kotlin capture service |
| `receiver/` | the PC program, in Rust |
| `protocol/` | [the wire format, specified](../protocol/README.md) |
| `install.sh` + `packaging/` | Linux distribution: 1-line installer, `.deb`/`.rpm`/`.AppImage` builders, AUR `earshot-git` (always latest) + `earshot-bin` |
| `tools/` | development helpers |
| `docs/` | the detailed guides the README links to, [how releases are signed](releasing.md), and the security review this repo cleared before it was published |
| `ROADMAP.md` | [what comes next](../ROADMAP.md), and what is not planned |

