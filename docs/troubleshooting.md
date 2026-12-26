# Troubleshooting

Back to the [README](../README.md). Installing for the first time? [docs/install.md](install.md) covers the steps people usually get wrong.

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
[does not check who is sending to it](../SECURITY.md). Scoped this way, the opening closes again when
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

**Your PC is not in the list.** The phone only searches its own network. If the PC is on another
subnet or behind a VPN, type the address the receiver shows into the field under the list.

**The receiver shows more than one address.** A PC on both Ethernet and Wi-Fi has one for each. Use
the one for the network your phone is on.

**Windows: the icon is green, but Discord hears silence.** You picked `CABLE Input` instead of
`CABLE Output`. If it is definitely the Output, check both ends of the cable are set to the same
format in Windows' Sound settings.

**Windows: the tray icon has disappeared.** Windows hides tray icons by default — click the `^`
arrow next to the clock, then drag the microphone icon out onto the taskbar so it stays.

**Windows: nothing happens when I double-click `Earshot.exe`.** It has no window by design; look next
to the clock. If it is not there either, run `earshot-console.bat` instead, which keeps a terminal
open and will say what went wrong.

