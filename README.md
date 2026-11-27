# Roku Subsonic

A sideloaded Roku channel that streams music from the household **Ampache** server
(`https://jams.murderforhope.org`) via the **Subsonic/OpenSubsonic** API.

## Build & sideload

```bash
make package          # creates build/roku-subsonic.zip
```

Then upload `build/roku-subsonic.zip` via the Roku developer web UI
(`http://<roku-ip>`) after enabling developer mode.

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
- `images/` — icons and splash screens

## Tracker

See `~/Obsidian/Projects/ampache-roku/` for tasks and feature spec.