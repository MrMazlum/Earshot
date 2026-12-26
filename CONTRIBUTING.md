# Contributing to Earshot

Earshot is a real-time audio project, and real-time audio breaks in ways ordinary software does
not: late is the same as wrong, and a glitch nobody can reproduce is still a glitch. The rules
below exist because of that, not because of taste.

What is planned, and what is not, is in [ROADMAP.md](ROADMAP.md). How a release gets signed is in
[docs/releasing.md](docs/releasing.md).

## Non-negotiables

**The audio callback does nothing but move samples.** No allocation, no locks, no logging, no file
or network I/O, no JNI or platform-channel calls. Cross a thread boundary with a lock-free ring
buffer and nothing else. A `println!` in a callback is a dropout.

**Audio goes over UDP and is never retransmitted.** TCP is for control only. A packet that arrives
late is worse than one that never arrives — waiting for it puts you further behind for the rest of
the call.

**One 20 ms frame per datagram, never coalesced.**

**150 ms glass-to-glass is a hard cap.** Any change that adds buffering states its cost in
milliseconds in the pull request.

**No latency number without a method, a device and a date.** "It feels instant" is not a
measurement, and neither is a number with no way to reproduce it.

**Nothing leaves the local network.** No analytics, no crash upload, no remote config, no phone
home. The README makes this promise to users, so the code has to keep it.

**Dependencies get a licence and maintenance check before they land.** GPL-3.0 compatibility is
required. Prefer no dependency at all.

## Protocol changes

[`protocol/README.md`](protocol/README.md) is the source of truth for what the two halves say to
each other — it specifies the datagram byte by byte. Changing the wire format means, in a single
commit: that file, a version bump, both ends updated, and the test vectors regenerated.

**Treat every datagram as hostile.** It arrives over UDP from anyone on the LAN, with no handshake
and no authentication. Bounds-check before indexing, and make sure no field an attacker controls can
decide how long a loop runs — that one has bitten this project already, in the reorder window.

## Building and testing

```bash
cd receiver && cargo test --locked && cargo clippy --locked --all-targets -- -D warnings
cd app && flutter test && flutter analyze
```

`--locked` is not optional: it builds exactly the dependency versions that are committed, and fails
instead of quietly resolving new ones. You need Rust 1.96 or newer, installed with
[rustup](https://rustup.rs); the `cargo` from Ubuntu 24.04's `apt` is too old.

CI builds the receiver on Linux, Windows **and** macOS on every push. There is no cross-compiler in
the usual development setup, so the Windows job is the only thing that compiles that target, and CI
is just as much the only place the Intel half of the macOS build is compiled. If either goes red,
that build is broken and nothing local would have caught it. Anything behind
`#[cfg(target_os = "windows")]` — and the `x86_64-apple-darwin` slice — should therefore be written
as if it will not be tested, with the platform-independent logic pulled out of it and unit-tested
where it can be.

**Everything printed to a terminal is plain ASCII** — no em dashes, no ellipsis characters, no
arrows. A Windows console is not reliably UTF-8, and on a Turkish or Western-European code page that
text becomes mojibake for the first thing a new user reads. Doc comments, Markdown and the Linux
tray's menu labels can have whatever typography they like.

## Never commit

Secrets, tokens, keystores, `key.properties`, `.env` files, service-account JSON — and equally:
home IP addresses, MAC addresses, SSIDs, device serial numbers, or voice recordings. Test data uses
made-up addresses for this reason.

Deleting one of these in a later commit does not remove it; it stays in the history and in every
clone. If something does get committed, rotate it rather than merely deleting it.

See [`docs/pre-open-source-checklist.md`](docs/pre-open-source-checklist.md).

## Reporting a security problem

Not here, and not in a public issue — see [SECURITY.md](SECURITY.md).
