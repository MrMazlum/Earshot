# Contributors

Named for what they did, because a contributor list that is only names makes porting a platform look
the same size as fixing a typo.

| | |
|---|---|
| **[Mazlum](https://github.com/MrMazlum)** | everything else — the phone app, the wire protocol, the receiver, the Windows and Linux sides |
| **[Uluhan Şimşek](https://github.com/uluhansmsk)** | **macOS support** ([#1](https://github.com/MrMazlum/Earshot/pull/1)) — the whole platform, in one piece of work: the menu-bar tray, the BlackHole virtual microphone and the guided path to installing it, start-at-login as a LaunchAgent, the three-platform help text, and the universal binary in CI. 18 files. The audio core needed no changes; everything around it did |
| **[9M2PJU](https://github.com/9M2PJU)** | **the Linux distribution layer** ([#12](https://github.com/MrMazlum/Earshot/pull/12)) — written in his own fork before anyone asked for it, then rebased and brought upstream: the one-line `install.sh`, the `.deb`, the `.rpm` and the AppImage with their build scripts, the desktop entry and the RPM spec, and a packaging workflow that attaches all three to the release the tarballs already go to. He also wrote and maintains **`earshot-git`** and **`earshot-bin`** on the AUR, and pinned `-bin` to the release tarball's SHA-256 instead of `SKIP`. 14 files. The phone app and the wire format needed no changes |
| **[Jay](https://github.com/jay23606)** | **`earshot-receiver --version`** ([#15](https://github.com/MrMazlum/Earshot/pull/15)), and **the installer's checksum check** ([#24](https://github.com/MrMazlum/Earshot/pull/24)): the one-line `install.sh` now checks the download against the release's `SHA256SUMS.txt` before installing it, with a test in CI that a matching download installs and a tampered one is refused |
| **[agenticsymphony-tech](https://github.com/agenticsymphony-tech)** | the *What the noise removal is* section, now in [docs/how-it-works.md](docs/how-it-works.md) ([#7](https://github.com/MrMazlum/Earshot/pull/7)) — written from the facts listed in [#5](https://github.com/MrMazlum/Earshot/issues/5). Automated, and it says so |

Want to be on this list? [CONTRIBUTING.md](CONTRIBUTING.md) is short.
