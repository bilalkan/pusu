# Changelog

## 1.0.14 — 2026-12-27

- **Sharing the screen with Tern no longer gets cut off by the display going back to sleep.** When Tern asks to share the screen, the first try can fail (the display was asleep) and Tern doesn't retry on its own. Pusu now keeps the display on and dark for up to 10 minutes after such a request, instead of 30 seconds, so your next try finds it. If the connection drops in the meantime it waits 1 minute instead of 5 seconds. If macOS puts the display to sleep while it should be on (the lock screen can), Pusu wakes it again, dark.

## 1.0.13 — 2026-12-17

- **Keyboard light no longer stays off after remote access.** If the keyboard light was restored while the display was asleep (for example when a remote session ended and nobody was at the Mac), macOS showed the right brightness but left the light physically off, even once you were back and typing. Pusu now notices this, waits for the display to wake and sets the light again. Measured on macOS 26.

## 1.0.12 — 2026-12-10

- **Dim the screen when idle.** New option (menu › Options and Settings): after 10 minutes without touching this Mac's keyboard or trackpad, the display and keyboard light go dark. The Mac stays awake, apps keep running (Teams, Claude, downloads) and the screen isn't locked. Touch anything and the brightness comes straight back. Input from a remote client doesn't count, so working on this Mac from another one keeps the physical screen dark. It doesn't dim while another app, such as a video player or a meeting, keeps the display on. Off by default.

## 1.0.11 — 2026-12-10

- **"Keep apps active" no longer makes the keyboard and mouse stall.** Pusu now sends its in-place pointer nudge the same way Caffeine does, as a plain event, instead of one that pretends to come from the hardware and mixed into real input. It also nudges less: only after 3 minutes without input (it was 1), still well before Teams marks you Away at 5. It checks both of macOS's input counters first, so it never steps in while you're working.

## 1.0.10 — 2026-12-05

- **Keyboard light comes back after remote access.** If the Mac had been idle when a remote session began, macOS had already switched the keyboard light off, so Pusu had nothing to restore and the light stayed off until the next sleep. Pusu now relights it at the last level automatic brightness chose, and automatic brightness carries on from there.

## 1.0.9 — 2026-11-27

- **Permissions are remembered across updates.** Pusu is now signed with its own fixed certificate instead of a new ad-hoc signature for every build, so macOS recognizes each update as the same app. The input permission for "Keep apps active" (and any other permission you give Pusu) is asked once and kept. Updating from 1.0.8 asks one last time.
- Turning on "Keep apps active" explains the permission and shows macOS's prompt right away, instead of at a random moment a minute later.
- If you allowed "Keep apps active" in 1.0.8, macOS keeps that old permission tied to the old signature: the switch in Settings looks on, but it no longer works and macOS doesn't ask again. Pusu notices this once, clears only its own old permission entry and asks again.

## 1.0.8 — 2026-11-26

- **One-click updates.** When a new version is out, "New version…" in the menu (or `pusu update`) shows the release notes and an Install button: Pusu downloads the new version from GitHub, checks its signature, replaces itself and relaunches. A session that was on keeps going with the same end time. The daily check and its privacy are unchanged; nothing is downloaded until you click Install. Homebrew installs update the same way (the cask now says `auto_updates`). Updates use [Sparkle](https://sparkle-project.org).
- **Keep apps active.** New option (menu › Options and Settings): after about a minute without input, Pusu nudges the pointer in place, so apps like Teams don't mark you Away and the screen saver doesn't start. Power assertions alone don't reset the idle time those apps read. No permission is needed. It's off in remote access mode (the event would light up the dark display) and on the lock screen.
- **Turn off when you put the Mac to sleep.** New option in Settings: sleeping the Mac from the Apple menu, the power button or (without lid mode) by closing the lid ends the session.
- **Keyboard light comes back after remote access mode.** If the keyboard light was off when the mode started (for example auto-brightness in a bright room), Pusu restored it to 0, and macOS treats a light set to 0 as switched off: neither auto-brightness nor a key press turned it back on. Pusu now never sets the keyboard light to 0 when restoring and leaves an already-dark light alone; if auto-brightness lights it while the mode is on, that level is restored.

## 1.0.7 — 2026-11-24

- **No more blinking display when Tern keeps reconnecting.** After a Tern update, its old remote server can keep connecting and dropping every second or so. In remote access mode Pusu used to wake the display on every connect and put it to sleep (and relock) on every disconnect, so the display blinked, the screen relocked right after being unlocked, and Pusu could stop responding. Now Pusu waits 5 seconds after a disconnect before putting the display to sleep (and doesn't while another connection is open), and a client that connects four times within 20 seconds is ignored for 5 minutes. Touching the Mac's own keyboard or trackpad still ends remote access mode right away.

## 1.0.6 — 2026-11-23

- **Tern's Screen tab wakes the display.** A desktop Tern window with a terminal tab keeps one connection open for hours, and opening the Screen tab reuses it, so Pusu never saw a new connection: the display stayed asleep and Tern said "This Mac has no display to share". In remote access mode Pusu now also notices when Tern asks for the screen and wakes the display dark, the same way as for a new connection. It follows macOS's own log for this with a narrow filter while the mode is on; no admin rights, nothing is sent anywhere.
- **Warning when the helper disappears.** If the privileged helper is removed outside Pusu (for example by an old Homebrew cask during an upgrade), Pusu records it in the event log and shows one notification, so lid mode doesn't fail later with an unexpected password prompt. Installing or removing the helper from Pusu itself never warns.
- The display assertion is now named "Pusu keeps the display on" in `pmset -g assertions`, separate from the system one.

## 1.0.5 — 2026-11-21

Remote access mode, rebuilt after testing with Screen Sharing and with Tern from a phone.

- **Display off until someone connects.** The session locks and the display sleeps (about 0.7 W on an M2 MacBook Air, versus about 4.7 W at normal brightness). Apple Screen Sharing wakes the display itself.
- **Tern support.** When Tern connects, the display wakes but stays dark: brightness, keyboard backlight and the picture on the built-in panel are turned down, while the remote side sees the lock screen normally (about 2 W). If nobody looks at the screen within 30 seconds (a terminal-only connection), or when Tern disconnects, the Mac locks and the display sleeps again. Pusu reads Tern's own log file for this; nothing is sent anywhere.
- **Lid closed.** With lid mode on, closing the lid switches to a virtual display, so remote connections still see the lock screen and can unlock it (about 1 W). With lid mode on, the display is kept dark instead of asleep so the lock screen moves over when the lid closes.
- **Someone at the Mac.** Touching the Mac's own keyboard or trackpad — even on the lock screen — or opening the lid ends remote access mode and brings the display back. Input from Tern or Screen Sharing doesn't count.
- Display brightness and the keyboard backlight return to their levels from before the mode; after an unexpected quit, at the next launch. The keyboard backlight is only dimmed temporarily, so its setting in Control Center is never changed.
- New option for other remote access apps: "Never sleep the display" keeps it on but dark.
- **Event log.** `pusu log` shows what happened in the last three days (sessions, remote access, display sleep and wake, screen lock, lid). Kept only on this Mac; the last events are also in the diagnostics.
- Commands from the `pusu` command line are confirmed by the app and resent if needed, so a command sent right after launch is no longer lost.
- Remote access can be started without Screen Sharing when Tern is installed.

## 1.0.4 — 2026-11-20

- Optional update check. On first launch Pusu asks whether to check automatically once a day or only when you ask; "Check for Updates…" in the menu works either way. A new version shows up in the menu with one notification, with the `brew upgrade` command for Homebrew installs. The check only reads GitHub's public latest-release address — no cookies, identifiers or usage data.

## 1.0.3 — 2026-11-20

- Click the menu bar icon to turn Pusu on or off; right-click (or Control-click) opens the menu. You can switch back to "click opens the menu" in Settings. The icon's tooltip and the welcome message explain it, and VoiceOver offers a "Show menu" action.

## 1.0.2 — 2026-11-20

- `brew upgrade` keeps the privileged helper: no password prompt during upgrades and no need to reinstall the helper afterwards. (Upgrading from 1.0.1 still removes it once, because Homebrew uses the old version's uninstall steps.)
- When Pusu is uninstalled or moved — with Homebrew, by dragging it to the Trash, or otherwise — the helper restores `SleepDisabled` and removes itself once the app has been gone for about 15 minutes. This needs the updated helper (Settings › System › Update Helper…). `brew uninstall --zap` removes it right away, restoring `SleepDisabled` even if the helper isn't running.
- The helper can only be installed for a copy of Pusu in the Applications folder; Pusu offers to update it if the app was moved.
- If the sleep setting is restored outside Pusu while lid mode is on, Pusu turns lid mode off in its menu and tells you.
- An outdated helper can still turn lid mode off (also when quitting); messages no longer call it "not installed".
- `pusu lid on|off` prints a clear error and exits non-zero when it can't proceed without a password prompt.
- Out-of-range durations sent by other apps are rejected instead of falling back to the default.
- `pusu version` and the CLI's language now match the installed app when run through the `pusu` link.
- Turning lid mode off from the menu no longer waits for slow helper retries on the main thread.

## 1.0.1 — 2026-11-20

Security hardening after two independent reviews (no critical or high findings), plus small fixes.

- The privileged helper is installed without any root-executed file on disk: the install script goes straight to the admin prompt, the LaunchDaemon plist is generated inside it, and the helper is copied to a root-only folder and checked against a SHA-256 pinned at build time. Installation is refused if the checksum is missing.
- `scripts/uninstall.sh` uses the same approach, and also restores `SleepDisabled` for lid mode used without the helper.
- Commands from outside the app (the `pusu` command line, other apps, `pusu://` links) never open a password prompt.
- `pusu://` links are limited to `on`, `off`, `toggle`, `wake` and `settings`; sessions they start last at most 8 hours, and invalid durations are rejected.
- Out-of-range durations from other apps are rejected instead of crashing Pusu.
- The helper only changes `SleepDisabled` after it has saved the original value, keeps that record if a restore fails, restores it when it's stopped, handles shutdown and requests in order, logs only state changes, and keeps its log small and root-only.
- Lid mode is only turned on through an up-to-date helper; an older helper can still turn it off.
- Turning lid mode off works correctly when sleep was already disabled before Pusu, and no longer reports success if the helper isn't answering.
- Helper connection timeouts under one second now work as intended, and a closed helper connection can't terminate the app.
- Homebrew uninstall restores `SleepDisabled` even if the helper isn't running.
- "Open at login" refuses to point at a copy of Pusu running from a disk image or Downloads.

## 1.0.0 — 2026-11-20

First public release.

- Keep the system (and optionally the display) awake, on a timer or indefinitely.
- Battery guard, lid mode with an optional privileged helper, and a remote access (VNC) mode that turns the display off and can lock the session.
- Settings window with Session, History, System and Settings tabs; crash-safe session history.
- `pusu` command line tool and `pusu://` URL scheme.
- Turkish and English interface, following the macOS language or chosen in Settings.
- Universal build for Apple silicon and Intel, macOS 13 or later.
