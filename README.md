# Earshot

**Use your phone as your PC's microphone — over Wi-Fi.**

<img src="docs/icon.png" alt="" width="88" align="right">

For PCs with no working microphone, or a bad one. Your phone listens, and Discord, Zoom, OBS and
everything else on the PC see an ordinary microphone.

Free, open source, no ads, no time limit, no account, no cloud. The audio stays on your own network.

[Download](#download) · [Quick start](#quick-start) · [Worth knowing](#worth-knowing) ·
[What works today](#what-works-today) · [Roadmap](ROADMAP.md) · [Help](docs/troubleshooting.md)

## Download

| | File | |
|---|---|---|
| 📱 **Phone** | [**earshot.apk**](https://github.com/MrMazlum/Earshot/releases/latest/download/earshot.apk) | Android. Sideload it — not on Play yet |
| 🪟 **Windows** | [**earshot-receiver-windows-x86_64.zip**](https://github.com/MrMazlum/Earshot/releases/latest/download/earshot-receiver-windows-x86_64.zip) | Also needs VB-Cable — free, once |
| 🐧 **Linux** | [**earshot-receiver-linux-x86_64.tar.gz**](https://github.com/MrMazlum/Earshot/releases/latest/download/earshot-receiver-linux-x86_64.tar.gz) | Ubuntu 22.04, Debian 12, Fedora 36 or newer. Also as `.deb`, `.rpm`, AppImage and on the AUR — [all the ways](docs/install.md#linux-pick-your-install) |
| 🍎 **macOS** | [**earshot-receiver-macos-universal.tar.gz**](https://github.com/MrMazlum/Earshot/releases/latest/download/earshot-receiver-macos-universal.tar.gz) | Apple silicon and Intel. Also needs BlackHole — free, once |

On Linux, one line does it:

```bash
curl -fsSL https://raw.githubusercontent.com/MrMazlum/Earshot/main/install.sh | sh
```

## Quick start

<img src="docs/demo.gif" alt="The phone app, end to end: two PCs found on the network and remembered by name, the microphone row opened on its two sources and its rate, the noise-cleaning switch with the line underneath saying whether the PC is actually doing it, Start pressed, and the quiet screen it collapses to — a ring that follows your voice, and mute" width="232" align="right">

### 🪟 Windows

1. **Install VB-Cable** — free, once. There is a right file and three wrong ones:
   **[which file](docs/install.md#installing-vb-cable-exactly-which-file)**
2. **Unzip Earshot and double-click `Earshot.exe`.** No window opens; a microphone icon appears
   next to the clock
3. **On the phone:** install the APK, tap your PC in the list, press **Start**
   *(Android warns about an unknown developer — [that's expected](docs/install.md#your-phone-will-warn-you))*
4. **In Discord**, pick **`CABLE Output`** as your microphone — **not** `CABLE Input`
   *([why](docs/install.md#why-your-microphone-is-called-cable-output))*

### 🐧 Linux

1. **Install it** — the one line above, or [a package](docs/install.md#linux-pick-your-install)
2. **Run `earshot-tray`**
3. **On the phone:** install the APK, tap your PC in the list, press **Start**
4. **In Discord**, pick **Earshot** as your microphone

### 🍎 macOS

1. **Install BlackHole** — `brew install --cask blackhole-2ch`, or from
   [existential.audio/blackhole](https://existential.audio/blackhole/)
2. **Unzip Earshot and open `Earshot.app`.** A microphone icon appears in the menu bar
   *(blocked as unverified? [here's why and the fix](docs/troubleshooting.md))*
3. **On the phone:** install the APK, tap your Mac in the list, press **Start**
4. **In Discord**, pick **`BlackHole 2ch`** as your microphone

The tray icon is 🔵 **blue** while it waits for your phone and 🟢 **green** while your voice is
arriving. Grey means stopped, red means something needs you.

**Nothing arriving?** On Windows it is almost always the firewall —
**[troubleshooting](docs/troubleshooting.md)** has the one-line fix.

## How it fits together

```
   YOU SPEAK
       ↓
   📱 phone mic  →  Wi-Fi  →  💻 PC  →  noise removal  →  "microphone"  →  Discord
```

The phone app listens and sends; a small background program on your PC receives it and hands it to
Windows, Linux or macOS as an ordinary microphone. Discord, Steam, OBS and everything else just see
"a microphone" in their dropdown.

**Why:** laptop microphones pick up the fan, the desk and your keyboard, and sit too far from your
mouth. Your phone is close and has several microphones. The noise removal runs on the **PC**, where a
much stronger model fits — strong enough for keyboards.
[How it works](docs/how-it-works.md).

## Worth knowing

- **Windows and macOS need one free extra driver** (VB-Cable, BlackHole) that you install yourself.
  Earshot only detects it and never downloads or runs anything for you
- **It only works on your own network.** No cloud, no server, no account, nothing collected
- **The audio is not encrypted**, and the receiver takes audio from anyone on your network while it
  is idle. Fine for most homes; worth choosing on purpose. Encryption is [planned](ROADMAP.md)
- **The APK is signed with the Android debug key.** Build it yourself if you would rather not trust it
- **Latency has not been measured yet**, so no number is claimed. The target is under 100 ms

The full version: [how it works](docs/how-it-works.md#the-honest-parts) and [SECURITY.md](SECURITY.md).

## What works today

| | Works | Not yet |
|---|---|---|
| 📱 **Android app** | records, compresses, sends, finds the PC by itself | only on its own subnet — anything further has to be typed |
| 💻 **PC receiver** | receives, survives loss and reordering, plays out or into a virtual mic | — |
| 🖱️ **PC tray app** | all three platforms: address, start/stop, start-at-login | no window, no level meter ([#22](https://github.com/MrMazlum/Earshot/issues/22)) |
| 🐧 **Linux** | works, its own virtual microphone included | — |
| 🪟 **Windows** | works, through VB-Cable | the input is called `CABLE Output` unless you rename it |
| 🍎 **macOS** | works, through BlackHole | unsigned download, so Gatekeeper needs a nudge |

**Next:** a permanent app signature, an easier Windows setup, encryption, then Google Play. The order,
and what is not planned, is in the **[roadmap](ROADMAP.md)**.

"Works" means it has run on very few setups so far. If it breaks on yours,
[tell us](https://github.com/MrMazlum/Earshot/issues/17).

## More

| | |
|---|---|
| [ROADMAP.md](ROADMAP.md) | what comes next, in order, and what is not planned |
| [docs/install.md](docs/install.md) | every Linux package, the exact VB-Cable file, the phone's install warning, device names |
| [docs/troubleshooting.md](docs/troubleshooting.md) | firewall, wrong network, silence in Discord, macOS Gatekeeper |
| [docs/how-it-works.md](docs/how-it-works.md) | noise removal, finding your PC, latency, the honest parts |
| [docs/building.md](docs/building.md) | build from source, run without the tray, repo layout |
| [protocol/README.md](protocol/README.md) | the wire format, for anyone writing another client |
| [CHANGELOG.md](CHANGELOG.md) | what changed in each release |

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) first — it is short. Found a security problem? Report it
privately: [SECURITY.md](SECURITY.md).

## Contributors

| | |
|---|---|
| **[Mazlum](https://github.com/MrMazlum)** | the phone app, the wire protocol, the receiver, Windows and Linux |
| **[Uluhan Şimşek](https://github.com/uluhansmsk)** | macOS support |
| **[9M2PJU](https://github.com/9M2PJU)** | Linux packages, the one-line installer, the AUR packages |
| **[Jay](https://github.com/jay23606)** | `--version`, and the installer's checksum check |
| **[agenticsymphony-tech](https://github.com/agenticsymphony-tech)** | the noise-removal docs |

What each of them did, in full: [CONTRIBUTORS.md](CONTRIBUTORS.md).

## Licence

GPL-3.0. Published after the security review recorded in
[docs/pre-open-source-checklist.md](docs/pre-open-source-checklist.md).
