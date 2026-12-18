# How Earshot works

Back to the [README](../README.md). The wire format itself is specified in [protocol/README.md](../protocol/README.md).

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
[what Earshot does not promise](../SECURITY.md#what-earshot-does-not-promise).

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

[SECURITY.md](../SECURITY.md) has the full list of what Earshot does and does not promise, and how to
report a problem privately.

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

[SECURITY.md](../SECURITY.md) has the full list of what Earshot does and does not promise, and how to
report a problem privately.

