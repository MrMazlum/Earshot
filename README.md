# Earshot

**Use your phone as your PC's microphone — over Wi-Fi.**

<img src="docs/icon.png" alt="" width="88" align="right">

Free, open source, no ads, no account, no cloud. Nothing ever leaves your home network.

## Download

| | File | |
|---|---|---|
| 📱 **Phone** | [**earshot.apk**](https://github.com/MrMazlum/Earshot/releases/latest/download/earshot.apk) | Android. Sideload it — not on Play yet |
| 🪟 **Windows** | [**earshot-receiver-windows-x86_64.zip**](https://github.com/MrMazlum/Earshot/releases/latest/download/earshot-receiver-windows-x86_64.zip) | Also needs VB-Cable — free, once |
| 🐧 **Linux tarball** | [**earshot-receiver-linux-x86_64.tar.gz**](https://github.com/MrMazlum/Earshot/releases/latest/download/earshot-receiver-linux-x86_64.tar.gz) | Nothing else to install. Ubuntu 22.04, Debian 12, Fedora 36 or newer |
| 🐧 **Linux .deb / .rpm / .AppImage** | [**releases page**](https://github.com/MrMazlum/Earshot/releases/latest) (`earshot_*_amd64.deb`, `earshot-*.rpm`, `Earshot-*-x86_64.AppImage`) | Same build, packaged — pick your distro's shape |
| 🍎 **macOS** | [**earshot-receiver-macos-universal.tar.gz**](https://github.com/MrMazlum/Earshot/releases/latest/download/earshot-receiver-macos-universal.tar.gz) | Universal — Apple silicon and Intel. Also needs BlackHole — free, once |

### 🐧 Linux: pick your install

```bash
# one line, latest release, user scope (sudo it for system-wide):
curl -fsSL https://raw.githubusercontent.com/MrMazlum/Earshot/main/install.sh | sh
```

```bash
# Debian / Ubuntu:
sudo dpkg -i earshot_*_amd64.deb; sudo apt-get install -f
# Fedora / openSUSE:
sudo rpm -i earshot-*.rpm   # or: sudo dnf install earshot-*.rpm
# any distro (portable, no root):
chmod +x Earshot-*-x86_64.AppImage && ./Earshot-*-x86_64.AppImage
```

```bash
# Arch: earshot-git rebuilds main on every install, so it is always the
# latest commit. earshot-bin is the pinned release binary, no compile.
yay -S earshot-git   # always latest
yay -S earshot-bin   # pinned release, instant
```

All four install the same two binaries (`earshot-receiver`, `earshot-tray`),
a menu entry and an icon. None of them enables start-at-login — run
`earshot-tray --install` yourself, or tick *Start at login* in the tray.

## Quick start

<img src="docs/demo.gif" alt="The phone app, end to end: two PCs found on the network and remembered by name, the microphone row opened on its two sources and its rate, the noise-cleaning switch with the line underneath saying whether the PC is actually doing it, Start pressed, and the quiet screen it collapses to — a ring that follows your voice, and mute" width="232" align="right">

### 🪟 Windows

1. **Install VB-Cable.** Free, once, three minutes — but there is a right file and three ways to
   pick the wrong one: **[read this first ↓](#installing-vb-cable-exactly-which-file)**
2. **Unzip Earshot and double-click `Earshot.exe`.** No window opens. A microphone icon appears next
   to the clock, and a notification says this PC is listening
3. **On the phone:** install the APK. **Your PC is already in the list** — tap it, press **Start**
   *(Android will warn you the developer is unknown — [that's expected ↓](#your-phone-will-warn-you))*
4. **In Discord**, pick **`CABLE Output`** as your microphone — **not** `CABLE Input`
   *([why it isn't just called "Earshot" ↓](#why-your-microphone-is-called-cable-output))*

### 🐧 Linux

1. **Install it** — one line above (tarball, `.deb`, `.rpm`, `.AppImage` or AUR — all the same build)
2. **Run `earshot-tray`.** This machine's address is in the icon's menu
3. **On the phone:** install the APK. **Your PC is already in the list** — tap it, press **Start**
4. **In Discord**, pick **Earshot** as your microphone

### 🍎 macOS

1. **Install BlackHole.** `brew install --cask blackhole-2ch`, or download it from
   **[existential.audio/blackhole](https://existential.audio/blackhole/)**. Free, open source,
   once — this is the macOS version of the VB-Cable step
2. **Unzip Earshot and open `Earshot.app`.** A microphone icon appears in the menu bar. Nothing
   else opens — the tray has no window by design
3. **On the phone:** install the APK. **Your Mac is already in the list** — tap it, press **Start**
4. **In Discord**, pick **`BlackHole 2ch`** as your microphone

---

The tray icon is 🔵 **blue** while it waits for your phone and 🟢 **green** while your voice is
actually arriving. Grey means stopped, red means something needs you.

**Nothing arriving?** On Windows it is almost always the firewall —
**[the one-line fix ↓](#troubleshooting)**.

## What it is

```
   YOU SPEAK
       ↓
   📱 phone mic  →  Wi-Fi  →  💻 PC  →  noise removal  →  "microphone"  →  Discord
```

The app on your phone listens and sends; a small background program on your PC receives it and hands
it to Windows or Linux as an ordinary microphone. Discord, Steam, OBS and everything else just see "a
microphone" in their dropdown — they never know it's your phone.

<details>
<summary><b>Why bother?</b></summary>

Laptop microphones sound bad. They pick up the fan, the desk and your keyboard, and you're sitting
too far away from them.

Your phone is much better at this. It has several microphones, and it is close to your mouth rather
than across the desk from it.

The noise comes out on the **PC**, not on the phone. That is where the processor is, so the model
there can be a far stronger one — strong enough for the hard case, which is not a fan or a hum but a
**keyboard**: a sound that starts and stops in a few milliseconds. It is on by default and the phone
switches it off and on while you are talking.

But you can't easily use your phone as your PC's mic. Today people join the Discord call twice, once
from a second account on the phone, which causes echo and a mess of audio settings.

</details>

**Earshot is a microphone, and only a microphone.** Audio goes phone → PC and never the other way.
Sending the call's audio back to the phone would make it a headset, which is a different program
with a different latency budget; it is deliberately out of scope rather than waiting in a queue.

<br>

---

# The details

Everything below is here when you need it. You should not need it to get started.

## What the noise removal is

The `noise removal` step in the diagram is **DeepFilterNet 3**, a noise-suppression model, and it
runs on the **PC**, not on the phone.

- **It is on by default.** The phone's own noise cleaner was removed after a keyboard could still be
  heard through it, so the PC does the cleaning instead
- **It costs about 20 ms** of delay. There is also a low-latency model that adds no delay and
  cleans a little less
- **It only applies to 48 kHz streams.** A 16 kHz stream comes from the phone's own call audio
  chain, which already cleans itself, so it is passed through untouched
- **The phone can switch it off mid-session**, and back on, while you are talking. `--clean off`
  on the PC overrides whatever the phone asks for

`earshot-receiver --help` has the full account.

## Installing VB-Cable, exactly which file

Windows will not let a program invent a microphone — that needs a driver signed by Microsoft — so
Earshot borrows one that somebody else already signed. This is the only awkward part of the whole
setup, and you do it once.

Go to **[vb-audio.com/Cable](https://vb-audio.com/Cable/)** and find the box titled
**"VB-CABLE Driver Pack"**. The file is `VBCABLE_Driver_Pack45.zip`, dated **2024**.

> ⚠️ **That page advertises five products at once.** Do **not** take *Hi-Fi Cable & ASIO Bridge* — it
> is dated **2014**, it sits near the top, and it reads like the safe established choice. It is a
> different product and it will not give you the device Earshot needs. Skip *VB-CABLE A+B* and
> *C+D* as well. You want the plain Driver Pack.

Extract the zip. There are **two** installers inside, and nothing in the zip says which is which:

| | |
|---|---|
| **`VBCABLE_Setup_x64.exe`** | **this one** — any PC from the last 15 years |
| `VBCABLE_Setup.exe` | only for 32-bit Windows |

**Right-click it → "Run as administrator".** Plain double-clicking looks like it worked and installs
nothing at all: Windows will not add a driver without administrator rights, and it does not tell you
that. Then click "Install Driver", accept the security prompt, and reboot if it asks.

The Windows zip contains a `START HERE.txt` with all of this, and the tray menu has *"How do I use
this?"* and *"It is not working..."* entries with the same advice — so you do not need this page open
while you do it.

## Your phone will warn you

The app is not on the Play Store and is not signed by a registered developer, so Android says so —
twice. The warning is correct, and it appears for every sideloaded app.

1. **While downloading**, Chrome may say the file "may be harmful". Choose **Download anyway** /
   **Keep**.
2. **While installing**, Play Protect says *"Blocked by Play Protect"* or *"unknown developer"*. The
   big obvious button is **Don't install**. Choose **More details → Install anyway**.

If you would rather not take our word for it, the source is right here and
`cd app && flutter build apk --release` produces the same thing.

## Why your microphone is called `CABLE Output`

Because it is VB-Audio's device, not ours. On Linux, Earshot creates its own input and names it
**Earshot**. On Windows it cannot: publishing an audio endpoint needs a kernel driver signed by
Microsoft, so Earshot plays into a cable somebody else already signed.

The two ends read backwards, which catches out everybody:

| | |
|---|---|
| **CABLE Input** | a *playback* device. Earshot plays into it, and finds it by itself |
| **CABLE Output** | a *recording* device. **This is the one you pick in Discord** |

**You can rename it.** Click the Earshot tray icon → *"Rename this input to Earshot..."*. It opens
the exact dialog for you and says which box to type in. Windows remembers the new name and every
application picks it up (Discord may need restarting first).

Earshot does not rename it for you on purpose: the name lives in `HKEY_LOCAL_MACHINE`, so writing it
would mean elevating to administrator in order to edit another vendor's driver settings — for a
cosmetic change you can make yourself in fifteen seconds.

## On macOS your microphone is called `BlackHole 2ch`

Same reason, different vendor. macOS will not let a program invent a microphone either, so Earshot
plays into **BlackHole** — a free, open-source virtual audio driver — and you pick that same device
as your microphone.

Unlike Windows, there is **nothing to get backwards**: BlackHole is a single device that is both an
input and an output, so Earshot plays into `BlackHole 2ch` and you record from `BlackHole 2ch`. One
name, both ends.

BlackHole installs once, from Homebrew (`brew install --cask blackhole-2ch`) or its own site, and
Earshot only ever *detects* it — it never downloads or runs the installer, the same as it does not
for VB-Cable. If you install the wider builds (16, 64 or 128 channels) rather than the 2-channel
one, Earshot will use whichever is present, but the name in Discord will be that build's.

## Troubleshooting

**Start with what the app itself says.** The phone shows `CONNECTED` only while the PC is actually
answering it, and its Network card carries the rest: which network the phone is on, whether the PC's
address is somewhere it could be reached from there, and how long ago the PC last replied.

**"This phone is on mobile data" — and Start is greyed out.**
Wi-Fi is off. The phone then has no route to a home address at all, and every packet is dropped
before it leaves the handset. Turn Wi-Fi on and join the network your PC is on. This failure used to
be invisible: the app streamed into nothing and said `LIVE` the whole time.

**"A different network from your PC".** Both ends are on Wi-Fi, but not the same one — a guest
network, or a second router. The app names both networks so you can see which is which. It does not
stop you trying.

**The phone says `NO ANSWER`, and the tray icon stays blue.**
The microphone is leaving the phone and nothing is coming back. First check the halves match: the
reply the phone waits for was added on both sides at the same time, so a **PC receiver older than
the app never answers** and the phone says `NO ANSWER` even while the audio is arriving perfectly.
Update the PC, or look at the tray icon to see whether it is in fact receiving.

After that, on Windows this is almost always the firewall: it drops incoming UDP for a program with no rule, and
the prompt that would have asked you needs an administrator, so it is often never shown at all. The
tray's *"It is not working..."* entry has this, and the console receiver prints it after 25 seconds
of silence. In an Administrator PowerShell:

```powershell
New-NetFirewallRule -DisplayName Earshot -Direction Inbound -Protocol UDP -LocalPort 47811 -Action Allow -Profile Private -RemoteAddress LocalSubnet
```

Then check this network is set to **Private**, not Public, in Windows settings — Public turns on the
firewall's strictest profile, and the rule above deliberately does not apply there.

The last two switches matter. Without them the rule is permanent, applies on every network profile
and accepts from any source — so the next café Wi-Fi your laptop joins can reach a receiver that
[does not check who is sending to it](SECURITY.md). Scoped this way, the opening closes again when
you leave your own network.

On Linux, if you run a firewall, scope it the same way rather than opening the port outright:

```bash
sudo ufw allow from 192.168.0.0/16 to any port 47811 proto udp
```

That is the range home routers usually hand out. If your addresses start `10.` or `172.16`–`172.31`,
use `10.0.0.0/8` or `172.16.0.0/12` instead — the receiver prints the address it is on.

On macOS, the firewall is off unless you turned it on, but once on it drops incoming connections for
a program with no rule and does not say so — the same silent failure as Windows, with no one-line
command to fix it. Open **System Settings → Network → Firewall → Options** and make sure Earshot is
allowed to accept incoming connections, adding it with **+** if it is not in the list. The tray's own
*Help* says the same thing, in the same words.

**macOS: "Earshot.app cannot be opened because the developer cannot be verified."** The build is not
notarized — that needs a paid Apple developer account — so Gatekeeper blocks it the first time.
Try to open it once, then go to **System Settings → Privacy & Security**, where an **Open Anyway**
button appears next to the Earshot entry; it asks for your administrator password. (The old
right-click → **Open** shortcut is not offered here because Apple removed it in macOS 15.)

Or clear the flag once and skip the dialog, which works on every version:

```bash
xattr -dr com.apple.quarantine Earshot.app
```

**macOS: green icon, but Discord hears silence.** You picked a different device in Discord's input
list. It has to be **`BlackHole 2ch`** — the same one Earshot plays into, not your speakers.

**Still nothing.** Guest Wi-Fi and "client isolation" block device-to-device traffic outright, and no
firewall rule will help. Turning on your phone's hotspot and joining the PC to it rules that out in a
minute.

**No code appears, just an address.** Your PC is on a network outside the private ranges, or on a
VPN. Type the address and port into the app instead.

**The code is for the wrong network.** A PC on both Ethernet and Wi-Fi gets a code for each; the
receiver lists them all. Use the one for the network your phone is on.

**Windows: the icon is green, but Discord hears silence.** You picked `CABLE Input` instead of
`CABLE Output`. If it is definitely the Output, check both ends of the cable are set to the same
format in Windows' Sound settings.

**Windows: the tray icon has disappeared.** Windows hides tray icons by default — click the `^`
arrow next to the clock, then drag the microphone icon out onto the taskbar so it stays.

**Windows: nothing happens when I double-click `Earshot.exe`.** It has no window by design; look next
to the clock. If it is not there either, run `earshot-console.bat` instead, which keeps a terminal
open and will say what went wrong.

## Finding your PC

**You do not type an address.** The app knocks on every address on your own Wi-Fi and lists whoever
answers — usually in a few milliseconds — and you tap the one you want. It remembers it, so the next
session is one press of Start.

Nothing new runs on the PC for this: the receiver has replied to packets it understands since the
release that made the phone's badge honest, and a knock is just a packet carrying no audio.

**When nothing appears**, there is an address field underneath the list, filled in as far as your
own subnet so there is one number left to type. You need it when the PC is on a different subnet,
behind a VPN, or listening on an unusual port — knocking only reaches your own network, which is
also why it cannot find a PC that is not on it.

⚠️ **Being found is not being trusted.** Anything on your network can discover a running receiver
the same way, and the receiver takes audio from whoever sends it. See
[What this does not protect you from](#what-this-does-not-protect-you-from).

## Why it feels instant

Voice chat is unusable if your words arrive late. So:

- **Wi-Fi, not Bluetooth.** Bluetooth's hands-free mode wrecks microphone quality — it's why you
  sound like a drive-thru speaker on a Bluetooth headset
- **Speed over perfection.** Audio lost on the way is skipped, never resent. Waiting for it would
  make you fall further and further behind
- **Small, fixed buffers**, and the delay they cost is on screen while it runs, in milliseconds

- **Compressed with Opus** — the same codec Discord uses — at about 32–40 kbps, roughly 4 KB a
  second. Earlier versions sent raw audio at about 770 kbps, which on a busy home network was the
  loudest thing Earshot did. A phone that cannot compress still sends raw audio and still works

**Target: under 100 ms** from your mouth to the other person's ear. That will be *measured* and
published here, or not claimed at all. It has not been measured, so it is not claimed.

## The honest parts

- **Windows needs one extra free program** (VB-Cable) so the PC can treat the stream as a real
  microphone. It is closed-source, made by VB-Audio and not by us, and you install it yourself from
  their site — Earshot only detects it and links to it, and never downloads or runs anything on your
  behalf. Shipping our own would need a Windows driver signed by Microsoft, which needs a registered
  company and hundreds of euros a year. Linux needs nothing extra
- **macOS needs one extra free program too** (BlackHole), for the same reason and with the same
  policy: an audio device is a driver macOS will not let a user program create, so you install
  BlackHole yourself and Earshot only detects it and points at its page. BlackHole is open source
  (GPL-3.0), which is why it is the one recommended here
- **It only works on your own network.** No cloud, no server, no account. That's deliberate — your
  microphone should not be reachable from the internet
- **Nothing is collected.** No analytics, no crash reports, no tracking. The code is public so you
  can check that yourself
- **Finding a PC is not proving who it is.** Anyone already on your network
  can send audio to a receiver that is sitting idle. While a phone is actually streaming, packets
  from anywhere else are ignored until it stops — which makes cutting into a live feed a deliberate
  act rather than an accident, and is not the same as stopping it
- **The audio is not encrypted.** It crosses your own Wi-Fi as plain samples, so anyone who has your
  Wi-Fi password and cares to look can hear whatever your phone's microphone is picking up, for as
  long as the app is streaming. On a home network that may be a trade you are happy with; it is worth
  making on purpose rather than finding out later. Encryption is planned and is not written yet
- **The Android APK on the releases page is signed with the Android debug key**, whose password is
  a published constant. It is fine to sideload if you trust this repository, and it is not evidence
  that you should — `cd app && flutter build apk --release` gives you the same app signed by you

[SECURITY.md](SECURITY.md) has the full list of what Earshot does and does not promise, and how to
report a problem privately.

## What works today

| | Works | Not yet |
|---|---|---|
| 📱 **Android app** | records, compresses, sends over Wi-Fi, finds the PC by itself | only on its own subnet — anything further has to be typed |
| 💻 **PC receiver** | receives, survives loss and reordering, plays out or into a virtual mic | — |
| 🖱️ **PC app** | tray icon on all three platforms: the address, start/stop, start-at-login — no terminal | no window, no level meter |
| 🐧 **Linux** | works, virtual microphone included (`--virtual-mic`) | — |
| 🪟 **Windows** | works — audio arrives, VB-Cable path, tray icon | the input is VB-Audio's `CABLE Output` unless you rename it |
| 🍎 **macOS** | works — receiver, menu-bar tray, BlackHole virtual microphone | the input is BlackHole's `BlackHole 2ch`, and the download is unsigned, so Gatekeeper needs a nudge |

**Also missing:** the PC → phone direction, automatic discovery, and encryption. Those are the next
steps, in that order.

**"Works" here means one person, one phone, two PCs.** It has not been through anyone else's Wi-Fi,
router or sound card yet. If it breaks on yours, that is worth an issue — it is the kind of thing
nobody can find alone.

## Build from source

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
code, whether the phone is connected, and a start/stop switch. The icon changes when audio is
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
| `protocol/` | [the wire format, specified](protocol/README.md) |
| `install.sh` + `packaging/` | Linux distribution: 1-line installer, `.deb`/`.rpm`/`.AppImage` builders, AUR `earshot-git` (always latest) + `earshot-bin` |
| `tools/` | development helpers |
| `docs/` | the security review this repo cleared before it was published |

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) first — it is short, and most of it is about the audio thread
and about not committing your own IP address. Writing another client? Everything you need is in
[`protocol/README.md`](protocol/README.md).

Found a security problem? Please report it privately — see [SECURITY.md](SECURITY.md).

## Contributors

Named for what they did, because a contributor list that is only names makes porting a platform look
the same size as fixing a typo.

| | |
|---|---|
| **[Uluhan Şimşek](https://github.com/uluhansmsk)** | **macOS support** — the whole platform, in one piece of work: the menu-bar tray, the BlackHole virtual microphone and the guided path to installing it, start-at-login as a LaunchAgent, the three-platform help text, and the universal binary in CI. 18 files. The audio core needed no changes; everything around it did |
| **[Mazlum](https://github.com/MrMazlum)** | everything else — the phone app, the wire protocol, the receiver, the Windows and Linux sides |
| **[9M2PJU](https://github.com/9M2PJU)** | **the Linux distribution layer** ([#12](https://github.com/MrMazlum/Earshot/pull/12)) — written in his own fork before anyone asked for it, then rebased and brought upstream: the one-line `install.sh`, the `.deb`, the `.rpm` and the AppImage with their build scripts, the desktop entry and the RPM spec, and a packaging workflow that attaches all three to the release the tarballs already go to. He also wrote and maintains **`earshot-git`** and **`earshot-bin`** on the AUR, and pinned `-bin` to the release tarball's SHA-256 instead of `SKIP`. 14 files. The phone app and the wire format needed no changes |
| **[agenticsymphony-tech](https://github.com/agenticsymphony-tech)** | the README's *What the noise removal is* section ([#7](https://github.com/MrMazlum/Earshot/pull/7)) — written from the facts listed in [#5](https://github.com/MrMazlum/Earshot/issues/5). Automated, and it says so |

## Licence

GPL-3.0. Published after the security review recorded in
[`docs/pre-open-source-checklist.md`](docs/pre-open-source-checklist.md) — which is kept in the repo
rather than deleted, because what was checked is more useful to a reader than the fact that it was.
