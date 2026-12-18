# Installing Earshot, in detail

The [README](../README.md) has the short version. This page has everything the short version skips.

## Linux: pick your install

```bash
# one line, latest release, user scope (sudo it for system-wide):
curl -fsSL https://raw.githubusercontent.com/MrMazlum/Earshot/main/install.sh | sh
```

The one-line installer checks what it downloaded against the release's `SHA256SUMS.txt` before
installing anything, and refuses on a mismatch. A release published without that file installs with
a warning that it could not be checked.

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

