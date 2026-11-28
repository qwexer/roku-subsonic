# Roku Subsonic

A sideloaded Roku channel that streams music from the household **Ampache** server
(`https://jams.murderforhope.org`) via the **Subsonic/OpenSubsonic** API.

## Build & sideload

```bash
make package          # creates build/roku-subsonic.zip
```

Then sideload `build/roku-subsonic.zip` via the Roku developer web UI
(`http://<roku-ip>`, digest auth, user `rokudev`) after enabling developer mode,
or via **Roku Dev Studio** (installed at `~/.local/share/roku-dev-studio/`,
MCP server `roku-dev-studio` wired into OpenCode) which drives the device
directly: sideload, launch, console, screenshots, keypresses.

Target device: Roku Streaming Stick+ at `192.168.68.63` ("Virus Stick"),
ECP set to Permissive. Dev password recorded locally.

## Enable Roku developer mode

1. On the Roku remote: `Home ×3, Up ×2, Right, Left, Right, Left, Right` → Developer Settings.
2. Enable installer, set a webserver password, note the Roku's IP.
3. From a browser on the LAN, open `http://<roku-ip>` and log in with the dev password.
4. Upload the zip and launch.

Record the Roku IP and dev password locally (not in the vault).

## Project layout

- `manifest` — channel metadata
- `source/main.brs` — entry point
- `source/screens/` — screen controllers
- `source/api/` — Subsonic client + auth
- `components/` — SceneGraph components (top-level, not under source/)
  - `HomeCard` — card component (poster + label) used by the home screen grids
  - `HomeScreen` — home screen: card grid (Search/Artists/Albums/Playlists/Settings) with icons, plus a recent-albums card grid loaded from the server
  - `NowPlayingScreen` — now playing: album art, title/artist/album, queue position, status, elapsed/total progress bar, transport controls (prev, rewind 10s, play/pause, fast-forward 10s, next), shuffle and repeat (off/all/one) toggles
- `images/` — icons and splash screens

## Tracker

See `~/Obsidian/Projects/ampache-roku/` for tasks and feature spec.