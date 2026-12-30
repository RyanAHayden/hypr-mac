# hypr-mac

My [Omarchy](https://omarchy.org) setup, rebuilt on macOS: the same keys, workspaces and look as my Linux
[dotfiles](https://github.com/RyanAHayden/dotfiles), in any Omarchy theme.

![Three tiled Ghostty windows (fastfetch, binds, yabai config) with the workspace bar top left](media/desktop.png)

- **Tiling** with yabai, binds through Karabiner. SUPER is either Cmd, and the binds follow Omarchy's
- **Instant workspaces** (1-10, plus a scratchpad), with no macOS slide. Alt-tab, minimize and fullscreen stay
  on the workspace you're on
- **Workspace bar** in the top left of the menu bar, drawn by a small native helper (`yabai-helper`), with a lock
  left of the notch while focus lock is on and a cup while the Mac is kept awake

  ![Workspace bar: S, 1-5 and the current workspace highlighted](media/workspace-bar.png)
- **Omarchy themes**: kitty, nvim, the window border and light/dark mode switch together from Raycast, and
  themes install from git like `omarchy theme install`
- **Linux-style keys** via Karabiner: Caps Lock is Ctrl, and Ctrl+C/V/S work in GUI apps
- **One command**: `./setup.sh` installs everything, stows the configs into `~`, applies the macOS settings and,
  with SIP off, grants every permission up front, so nothing prompts

Built from yabai, JankyBorders, Karabiner-Elements, kitty, LazyVim and zsh. Everything is a plain config
file stowed into `~`. Older setups are in git history.

## Setup

1. **Turn SIP off first** (optional, but do it before running setup). Recovery (hold power at boot > Options >
   Utilities > Terminal):

   ```sh
   csrutil disable
   nvram boot-args=-arm64e_preview_abi
   ```

   Reboot. With SIP off, setup writes every privacy permission straight into the TCC databases (kitty/Terminal
   get everything, plus yabai, AltTab, MiddleClick, Karabiner, OpenWhispr and scripting System Events), so you don't
   click through Allow prompts. It also disables `systemstatusd` (the purple/orange privacy dots), adds a sudoers
   rule so yabai loads its scripting addition (instant Space switching, Space creation, swapping, opacity), and
   creates the 11 Desktops. `csrutil enable` in Recovery turns SIP back on.
2. `./setup.sh` - installs packages, stows using --adopt (the end lists any existing files that
   replaced the repo's, with the command to put the repo's back), and applies the macOS settings, dark mode and wallpaper. Re-run it after upgrading yabai (the
   sudoers rule and permissions pin the binary). It also turns off automatic macOS update
   downloads/installs (security responses still install): check yabai supports a new macOS before upgrading, and
   install minor updates by hand from Software Update ("Other updates" lists same-major ones).
3. Approve Karabiner-Elements' driver (General > Login Items & Extensions) and log out/in. With SIP on you also
   have to do the rest by hand: grant Accessibility (yabai, Karabiner-Console-User-Server, AltTab, MiddleClick), Input Monitoring
   (Karabiner-Core-Service), give kitty and Terminal every Privacy & Security permission (Full Disk Access,
   Accessibility, Input Monitoring, Screen Recording, App Management, Developer Tools), re-run setup.sh from
   kitty (silences AltTab's monthly screen recording prompt) and add 11 Desktops in Mission Control. OpenWhispr
   asks for Microphone, Accessibility and Input Monitoring the first time you press Right Option.

## Keys (Cmd = SUPER, Cmd+Option = SUPER+ALT)

Modifiers are laid out like Linux, via Karabiner-Elements (`.config/karabiner/karabiner.json`):

| Physical key | Becomes | Used for |
|---|---|---|
| Caps Lock | Ctrl | Same as Ctrl (SUPER+Caps Lock tapped, or SUPER+Ctrl, toggles real Caps Lock, e.g. to turn off a stuck light; held, it's still Ctrl for SUPER+Ctrl binds). macOS also maps it to Ctrl on the built-in keyboard (hidutil), so it stays Ctrl around sleep/wake while Karabiner has let go, and that keyboard's own caps lock flag is cleared (stuck on, it turned caps lock on at every sleep) |
| Ctrl | Linux-style Ctrl | Ctrl+C/V/S/T/W/F/Z/1..0... = Cmd+... in GUI apps (not Ctrl+H: Cmd+H hides the app; in Obsidian Ctrl+D/U/R/H/L and in VS Code Ctrl+D/E/I/J/K/L/N/O/R/U/V/W/Y stay Ctrl for vim mode and pane switching; with Shift they're Cmd+Shift again in VS Code, e.g. Ctrl+Shift+D/E = debug/explorer, except Ctrl+Shift+H/J/K/L (resize) and Ctrl+Shift+G (Source Control) which stay Ctrl), Ctrl+arrows/Backspace = word jump/delete, Home/End = line start/end. Real Ctrl in kitty/Terminal (copy/paste there is Ctrl+Shift+C/V) and in games (anything run by `java` such as Minecraft, Steam and Epic games), so Ctrl-to-sprint can't Cmd+Q/Cmd+W them |
| Option | Alt | Never bound alone, so nvim/tmux get Meta (M-h, M-1..9, M-Enter) from either side. Outside terminals Alt+[ / Alt+] are back/forward (Cmd+[ / ] do nothing) |
| Cmd (either) | SUPER | All window manager binds (`bindings.conf`); in Moonlight and lumen only right Cmd, left Cmd is the host's Super. Unbound Cmd combos still reach apps: Cmd+C/V/X, Cmd+Q (Cmd+Tab is AltTab) |
| Fn+H/J/K/L | Arrows | Everywhere, Shift works for selecting |

Finder keys follow Dolphin: Return opens, Fn+F2 renames (Return/Esc then finish, as after Ctrl+Shift+N new folder; a
name started by slow-clicking it needs a click away instead, since Karabiner can't see it), Ctrl+X cuts files (Finder
can't, so it copies and the next Ctrl+V moves them with Cmd+Option+V), Ctrl+L goes to a path (Cmd+L would make an
alias), Ctrl+H shows hidden files, Fn+Backspace (Delete) moves to the Trash, Alt+Up / Left / Right go to the parent
folder / back / forward.

The binds live in `.config/binds/bindings.conf` (skhd-style lines: `super + shift - b : command`, `send` for a
key, `repeat` for binds that repeat while held). `binds-apply` turns it into a Karabiner rule, and a LaunchAgent runs
it on every save, so changes are live as soon as you save. Karabiner reads the keyboard below macOS's Secure Input,
so binds work in password fields too (skhd's event tap gets nothing there, and the key went to the app: SUPER+S
saved the page). Commands run from Karabiner-Console-User-Server, which needs Accessibility (setup grants it with
SIP off). SUPER is either physical Cmd. Karabiner's Ctrl shortcuts send Cmd too, but its rules never see their own output, so
Ctrl+S saves instead of firing SUPER+S. Karabiner lets go of the keyboard on sleep and takes it back 2-3 s after
waking (~1.5 s for macOS to report powered on, ~1 s for its virtual keyboard to be ready); keys pressed in that gap
reach apps unmapped. If Ctrl shortcuts stop working, `fixkeys` (or "Fix Keyboard" in
Raycast) restarts Karabiner. Screenshots move to Ctrl+Shift+3/4/5 (Ctrl+Option+Shift+3/4 to
the clipboard) and Spotlight's Cmd+Space goes to Raycast. Full list: `.config/binds/bindings.conf` (Cmd+I lists them in fzf, type to filter).

| Key | Action |
|---|---|
| Cmd+Return / Cmd+Option+Return | kitty / kitty in tmux `Work` |
| Cmd+Space | Raycast (its own hotkey, so it toggles) |
| Cmd+Tab / Cmd+Shift+Tab | AltTab (window switcher with previews), replacing the macOS app switcher. While it's open (a Karabiner rule, like the Linux switcher): Esc cancels, H/J/K/L move (as arrow keys), W closes / S or M minimizes (or restores) the selected window without leaving the switcher, / searches |
| Cmd+Shift+B / Return / Option+B | Zen / blank window / private window |
| Cmd+Shift+F, N, T | new Finder window, nvim, btop |
| Ctrl+Shift+Escape, Cmd+Ctrl+T | Activity Monitor (task manager) |
| Cmd+Shift+C, M, / | Discord, Spotify, KeePassXC, on the scratchpad (their windows always open there) |
| Right Option | dictate with OpenWhispr, like Right Alt in dotfiles: tap to start, tap to stop, the text is pasted where you type (local models, nothing leaves the Mac) |
| Cmd+Option+Space | macOS Dictation (setup gives it a hidden F19 shortcut) |
| Cmd+W / Cmd+Shift+W / Cmd+Q | close / force kill / quit the app (in kitty, which runs every terminal window, just closes this one) |
| Cmd+M / Cmd+Option+M | minimize (instant: parked on hidden Space 12) / bring back the latest |
| Cmd+H/J/K/L, Shift+H/J/K/L | focus / move (warp) |
| Cmd+1..0, Shift+1..0 | Space / move window to Space |
| Cmd+A/D, Shift+A/D | prev/next Space / move window there |
| Cmd+F, Cmd+T, Cmd+\ | fullscreen (border in the theme's zoom colour, no hover focus; stays on the workspace, so focusing another window fullscreens that one), float, toggle split |
| Cmd+O | pop window out: float centered, on every Space, above tiled windows (again: put back) |
| Cmd+Shift+O | focus lock: new windows open without stealing focus (a lock shows left of the notch) |
| Cmd+Ctrl+F | tiled fullscreen (fill its split only) |
| Cmd+Option+F | native macOS fullscreen. Its Desktop belongs to the workspace it came from (`.local/bin/fs-origin`): "F" right after it in the bar, Cmd+A/D cycle through it there, and that workspace's number reaches it (when it has no other windows, or press it again) |
| Cmd+-/= (+Shift, +Option, +Ctrl) | resize width (Shift: height; Option: a little, Ctrl: a lot) |
| Cmd+Backspace | focused window fully opaque on/off, like Omarchy (unfocused windows are see-through, and the apps in `.config/yabai/see-through` - kitty, Finder... - slightly while focused too) |
| Option+Backspace / Shift+Option+Backspace | unfocused windows more / less see-through |
| Cmd+Shift+Backspace | toggle gaps and borders on every Space |
| Cmd+Option+L / Shift+Option+L | cycle Space layout bsp -> stack -> float / back |
| Cmd+G, Cmd+Option+arrows | group (yabai stack) with neighbour / ungroup, move window into the group that way |
| Cmd+Option+Tab, Cmd+Ctrl+Left/Right | next/prev window in the group |
| Cmd+S / Cmd+Option+S | scratchpad (11th Space, S in the bar): go there and back / send window there (from it: back) |
| Cmd+Shift+Option+1..0 | move window to that Space without following it |
| Cmd+Ctrl+Tab | back to the previous Space |
| Cmd+Ctrl+Shift+H/J/K/L or arrows | move window to the display that way |
| Ctrl+Option+Tab (+Shift) | focus next (previous) display |
| Cmd+Shift+Option+arrows | move the whole Space to the display that way (renumbers Spaces) |
| Cmd+Ctrl+M | mirror displays (macOS Cmd+F1) |
| Cmd+Escape | system menu (native, centered): lock, sleep, keep awake with lid closed, reopen apps at login (off by default), relaunch yabai (and reapply the binds), log out, restart, shut down. Also in Raycast as "Power: ..." |
| Cmd+Ctrl+V / Cmd+Ctrl+E | Raycast clipboard history / emoji picker |
| Cmd+Ctrl+Shift+Space | theme picker (Raycast "Switch Theme", see Themes) |
| Cmd+Ctrl+Space | next wallpaper in the theme (Raycast "Set Wallpaper" picks from a grid) |
| Opening a text/code file | nvim in a new kitty window (`.local/bin/term`: new windows come from the running kitty, not a new instance each) (setup makes `~/Applications/Nvim.app` the default with duti; never TextEdit, except RTF) |
| Raycast "Create App Shortcut" | makes `~/Applications/<Name>.app` that opens a file/folder/URL or runs a shell command, launchable from Raycast |
| Cmd+Ctrl+B / W / P | Bluetooth / Wi-Fi / Battery menu from the menu bar |
| Cmd+Ctrl+N | toggle Night Shift (`.local/src/night-shift.swift`) |
| Cmd+Ctrl+C | capture menu: macOS screenshot/recording toolbar |
| Cmd+, / Cmd+Shift+, | dismiss the newest notification / clear all (`.local/src/notifications.swift`) |
| Cmd+Ctrl+, , Cmd+Shift+Option+, | Notification Center (history) |
| Cmd+/ , Cmd+Option+/ | display scaling: bigger / more space, through the Retina "Looks like" sizes (`.local/src/display-scale.swift`) |
| Cmd+Ctrl+D, Cmd+Shift+Q | Displays settings, Calculator |
| Cmd+Shift+I, Ctrl+Shift+I | promote to largest, mirror split |
| Cmd+Shift+Space | toggle menu bar auto-hide (the workspace bar hides with it) |
| Cmd+Shift+S | screenshot: select an area, copied to the clipboard (Ctrl+Shift+4 saves to a file) |
| Cmd+Ctrl+S | Sound panel from the menu bar (output device, volume) |
| Option+Tab / Option+Shift+Tab | cycle focus through the windows on this workspace, floating ones too (Cmd+Tab is AltTab, all windows) |
| Hover | focuses the window under the mouse and brings it to the front (yabai `focus_follows_mouse autoraise`) |
| Cmd+drag / right-drag | move / resize window (yabai takes Cmd+click; three-finger middle click opens links in a new tab) |
| F4 / F5 | keyboard brightness down / up (instead of Spotlight / Dictation) |
| F3 | screenshot the full screen to a file (instead of Mission Control) |
| Fn+F1…F12 | plain function keys for apps: setup turns off macOS's Show Desktop (F11) and Dashboard (F12) shortcuts |
| (off) | hot corners, Sequoia drag-to-edge tiling, click-wallpaper-to-show-desktop, Ctrl+Space input switching (tmux prefix), Cmd+Option+Space Finder search, Mission Control (F3, four-finger swipe up, Ctrl+Up), App Exposé (four-finger swipe down, Ctrl+Down), Ctrl+arrows (Desktop left/right), Ctrl+F1…F8 keyboard navigation, Fn+Ctrl+arrows window tiling, reopening apps after restart/log out (toggle in the Cmd+Escape menu), Tailscale's floating window (plain menu-bar menu instead) |

### Transparency

Focused windows are fully opaque and unfocused ones fade (needs the scripting addition). Where to change it:

- **Apps that stay slightly see-through while focused**: `.config/yabai/see-through`, one app per line (kitty,
  Terminal, Finder, Obsidian, VS Code, Discord, Spotify). Read on every focus change, so edits apply right away. An
  app's name: focus it and run `yabai -m query --windows --window | jq -r .app`
- **How see-through unfocused windows are** (0.8): `normal_window_opacity` in `.config/yabai/yabairc`, or
  Option+Backspace / Shift+Option+Backspace live
- **How see-through the listed apps are while focused** (0.95): `seeThroughOpacity` in `.local/src/yabai-helper.swift`
  (rebuilt by `setup.sh`)
- **One window**: SUPER+Backspace makes the focused window fully opaque, focused or not, until pressed again

### Dictation (OpenWhispr)

Like dotfiles: OpenWhispr with a local speech model and OpenWhispr's 4B text-edit model to clean up the text, tap Right
Option to start and stop. The speech model is NVIDIA's Parakeet TDT v3 as the app's CoreML build, on the Neural Engine,
not OpenWhispr's Ribbon 1 (dotfiles' model): Ribbon 1's CoreML build drops whole stretches of speech, often everything
after the first pause. Setup installs the
cask, writes `~/Library/Application Support/open-whispr/.env`, downloads both models (`.local/bin/openwhispr-models`,
URLs and checksums from the installed app) and, before the app first starts, `.local/bin/openwhispr-seed` writes the
rest of the settings into its Local Storage: setup wizard done, no account, local models, Right Option, overlay in
the middle and only while dictating, no "Meeting detected" prompts. It opens at login, in the menu bar. Change
anything in its settings afterwards; setup doesn't overwrite them (delete `.prefs-seeded-v2` there and quit the app
to seed again). `openwhispr-seed KEY=VALUE...` sets single keys on an existing profile, with the app quit.

## Themes

Omarchy themes work as they are. `.local/bin/theme` (`theme list | current | set NAME | install GIT-URL | remove NAME |
update`) reads a theme's `colors.toml` the way Omarchy does, and the Raycast extension in `raycast-extension` ("Switch
Theme", "Install Theme"; setup imports it) is its picker. Setting a theme:

- kitty: `~/.local/state/theme/kitty.conf`, which kitty's config includes, reloaded live (SIGUSR1)
- nvim: `~/.local/state/theme/neovim.lua`, linked in as `lua/plugins/theme.lua` and hot-reloaded like on Omarchy
  (the theme's own file, or aether in its colours)
- window border (JankyBorders): the theme's accent. A zoomed window (Cmd+F) gets the theme's blue instead, or its
  magenta where blue is about the border's colour (Omarchy has no colour for this); `border_zoom` in a `colors.toml`
  sets it
- macOS dark/light mode: the theme's `mode` (or `light.mode` file, or how bright its background is)
- wallpaper: the theme's first one, or yours for themes without any (hypr-mac's). Whatever's on the desktop that a
  theme didn't put there counts as yours. `theme wallpaper keep` (Raycast: the wallpaper dropdown in Switch Theme's search
  bar, or Cmd+B) leaves yours up instead. `theme wallpaper keep FILE|URL` (Raycast: "Add Wallpaper Image" in Set Wallpaper, which takes a
  file, path or URL, or the image selected in Finder) adds that image to yours, `~/Pictures/Wallpapers`, and keeps it up.
  Theme wallpapers' copies stay out of that folder, in `~/.local/state/theme/wallpapers`
- picking another of the theme's wallpapers: `theme wallpaper next` (Cmd+Ctrl+Space), `theme wallpaper set FILE`, or
  Raycast's "Set Wallpaper" grid, which lists yours (everything in `~/Pictures/Wallpapers`) below the theme's. The pick sticks
  when that theme is set again
- tmux, btop, bat and the prompt use the terminal's 16 colours, so they follow kitty

Themes: clones in `~/.config/omarchy/themes` (`theme install` or `omarchy-theme-install`, which take the
line omarchy.org shows as it is), Omarchy's own (a sparse checkout of its repo in
`~/.local/share/omarchy-themes`, colours only; a theme's wallpapers are fetched when it's first set), and hypr-mac's in `themes/`, linked in by setup: ryha-silver (the
original OLED look), Tokyo Night OLED, and Midnight and Starlight after the MacBook Air's finishes. `border` in a
`colors.toml` sets the border apart from the accent.

## Workspace bar

The workspaces are drawn over the left side of the menu bar (Apple and app menus, up to the notch; on every display)
by `yabai-helper` (`.local/src/yabai-helper.swift`, built to `~/.local/bin/yabai-helper`, run by the
`com.ryha.yabai-helper` LaunchAgent). Clicks pass through it, and it disappears while the mouse is over it or a menu
opened from the bar is showing, so the Apple and app menus stay usable.

yabai-helper also does the focus fixes, natively and over yabai's socket (no bash/jq per event, so a few ms):
when focus moves to another window (new window, alt-tab, close) and the mouse isn't in it, it moves the mouse there,
so hover focus doesn't hand focus back; after a close, minimize or quit it focuses the next window on the Space
(macOS leaves focus on nothing); and it does the instant alt-tab jump across Spaces (scripting addition only).
yabai signals ping it with `notify-post` (`.local/src/notify-post.c`; `notifyutil` takes ~100 ms). The window and
workspace binds (SUPER+N, A/D, moves, scratchpad, Option+Tab, resize, groups, close/kill/quit) run in it too: the bind
sends the command with `wmctl` (`.local/src/wmctl.c`, ~1 ms) and the helper runs them one at a time in the order
pressed, a few ms each instead of ~15 ms of bash + yabai + jq.

Workspaces 1-9 and 10 sit on SUPER+1..0; SUPER+A/D cycle through them and wrap around. SUPER+M doesn't use macOS minimize (its ~300 ms animation can't be turned off): yabai-helper parks the window on
hidden Space 12 instantly, and it comes back to the workspace you're on with SUPER+Option+M, by switching to its app
(Dock, Cmd+Tab, Raycast) or by picking it in AltTab. Real minimize (yellow button) still works: the window is kept sticky while
minimized, so restoring it brings it up on the current workspace.
The scratchpad is the 11th Space (`Binds.pad` in yabai-helper): a normal tiled workspace where Discord, Spotify and
KeePassXC live. It stands in for the workspace you came from: that slot in the bar stays lit and shows S, SUPER+A/D go
on from that one (from 2, SUPER+S then SUPER+A goes to 1), and its wallpaper is dimmed, like Hyprland's special workspace.
Workspaces 1-5 always show, higher ones when occupied; current = white pill, occupied = white, empty = grey.

SUPER+Shift+P pauses/resumes yabai entirely (`.local/bin/yabai-pause`): yabai owns SUPER(Cmd)+drag and can't tell
left Cmd from right, so this is how Cmd-drag reaches macOS. While paused nothing tiles, the bar stops updating,
workspace keys do nothing, and alt-tab won't jump to other Spaces.

## Crash notifications

macOS's "X quit unexpectedly" dialog is off (`CrashReporter DialogType none`). Instead, `crash-notify`
(`.local/src/crash-notify.swift`, built into `~/.local/share/crash-notify/CrashNotify.app`, run by the
`com.ryha.crash-notify` LaunchAgent) watches `~/Library/Logs/DiagnosticReports` and posts a notification for each
app crash. Clicking it opens kitty with `cld` in `~/.cache/crashes`, asked to explain the crash report and the
process's last 5 minutes of log (saved there when it crashed). Apps you close with SUPER+W, SUPER+Shift+W or SUPER+Q
are marked by yabai-helper first (`~/.cache/quiet-crash`), so the ones that crash on their way out (KeePassXC) stay silent.

## Shell

`.zshrc` ports Omarchy's `default/bash` (emacs keys like readline) plus the Linux `.bashrc`:

| | |
| --- | --- |
| Up / Down | history matching what's typed so far (`ssh`↑ → `ssh rycs`) |
| Tab / Shift+Tab | case-insensitive completion menu, forward / back; `**`Tab = fzf picker (`vim **`, `cd **`) |
| Ctrl+R / Ctrl+T / Alt+C | fzf history / insert file / cd into dir |
| `cd x` | normal cd, falls back to zoxide (most used dir matching `x`); `z`, `zi` work too |
| `ls` `lsa` `lt` `lta` | eza long / all / tree / tree all |
| `ff` `eff` `sff host:dir` | fzf with bat preview / open pick in nvim / scp pick |
| `n` `g` `d` `c` `t` | nvim (`.` with no args), git, docker, claude, tmux attach-or-new `Work` |
| `gcm` `gcam` `gcad` `ga` `gd` | git commit -m / -a -m / -a --amend, new worktree+branch / remove it |
| `fip host port…` `dip port…` `lip` | ssh port forwards: start / stop / list |
| `compress dir` `decompress f` | tar.gz |
| `ssh` | resets mouse/alt-screen junk after a drop and reconnects sessions that were up 30s+ |
| Ctrl+V in ssh (kitty, or tmux in it) | pastes an image copied on the Mac into Claude Code on the server: `.local/bin/ssh-paste-image` sends it to the server's `/tmp` and pastes the path (needs key login; anything else on the clipboard is a normal Ctrl+V) |

Ctrl+X Ctrl+E opens the command line in nvim. Prompt is starship with the Linux `.config/starship.toml`, in the theme's foreground (ANSI white) instead of cyan.

## Sacrifices vs Omarchy

- With SIP on (see above for turning it off), no yabai scripting addition: Space switching goes through macOS's Switch to Desktop shortcuts (setup puts them on ctrl+alt+cmd+N; slide animation;
  Accessibility > Reduce motion makes it a fade), Desktops are created by hand, and window opacity, pop out (sticky/on top),
  scratchpad toggle-back, silent moves, previous Space and moving Spaces between displays don't work (they need the SA).
- No pseudo-tiling, Quake console, notification binds, save/restore width, window labels.
- Raycast is trimmed down by setup (compact window, AI and upsell commands off, script folder added):
  `.config/raycast/settings.sql` is written into its encrypted settings database. Raycast has to have been opened
  once first. To change it, flip things in Raycast Settings and re-dump its `raycastConfiguration` table.
- Not ported (Linux/desktop only): gaming (stretched res, MangoHud caps, gamescope, crosshair, xpadneo), Sunshine,
  sddm/limine/plymouth, TPM2, reboot-to-windows, GPU toggle, monitor mirror/TV/pin, window labels,
  per-window volume, SUPER+scroll zoom (use Accessibility > Zoom with a modifier), `clds` (Linux sudo wrapper). `c` runs `cld` (claude, bypass permissions, auto-trusts $PWD).
- Substitutes: Dolphin -> Finder, wiremix/bluetui -> System Settings, quickshell switcher -> AltTab,
  voxtype -> macOS Dictation (OpenWhispr is the same as dotfiles), bash -> zsh (`.zshrc`), Waybar -> native menu bar + top-left workspace overlay.
- Menu bar is pitch black on any wallpaper: macOS 15 has no menu bar colour setting (Reduce transparency makes it
  solid grey), and the menu bar takes the colour of the wallpaper under it, so `set-wallpaper` paints a black band
  across the top of the copy it sets (`wallpaper-band`, sized from the window server's menu bar height).
- Moonlight is set up for remote desktop, not games: native fullscreen (own Space) at 2560x1600, the screen below the
  notch, auto-adjusted bitrate (44 Mbps). When a stream window opens, yabai runs `moonlight-stream`, which runs `clip-sync`, a two-way text
  clipboard over SSH from this Mac (Moonlight has none) until the window closes. Then `moonlight-quit` quits the app
  on the host (what Ctrl+Alt+Shift+Q does), so closing the window or Moonlight doesn't leave the session open there. Hosts are matched by stream window
  title in `moonlight-stream`. Karabiner sends left Ctrl (and Caps Lock) as right Ctrl in Moonlight: the work
  laptop's PowerToys Keyboard Manager swallows a left Ctrl coming in through Sunshine, which drops Ctrl from
  shortcuts or leaves apps thinking it's still held. Moonlight captures system keys (otherwise it drops Cmd), and left Cmd is the
  host's Super: `binds-apply` turns every SUPER bind off on left Cmd while Moonlight is frontmost, so this
  Mac's binds are only on right Cmd in a stream (unbound right Cmd combos still reach the host as
  Super). Cmd+Tab stays AltTab on either Cmd. SUPER+drag reaches the host too: yabai's drag modifier is Fn while
  Moonlight is frontmost (it takes every Cmd+click otherwise), and the mouse is in remote desktop (absolute) mode. Host side (not in this repo): the work laptop's Sunshine streams whatever its primary screen is and leaves the
  display layout alone: its own screen (mirrored with the virtual display, and left on) at its own resolution, or the
  virtual display with the lid closed. Pinning it to the virtual display failed while mirrored. It keeps its Windows cursor (blanking it caused trouble);
  omarchy-desktop's and omarchy-corsairai's Sunshine (Desktop app prep command) stream a headless output sized to
  the client (dotfiles `bin/stream-display`), so the stream is this screen's 2560x1600.
- lumen (`dev.lumen.desktop`) gets the same treatment as Moonlight in Karabiner, `binds-apply` and yabai: left Cmd is the
  host's Super, right Cmd this Mac's binds, left Ctrl goes as right Ctrl, SUPER+drag reaches the host. Set Input grab to
  Always in lumen and allow it under Accessibility. While it streams, `lumen-stream` runs `clip-sync` for its host.
- Syncthing runs always (brew service) instead of being bound to a mount.
- The nvim (LazyVim) config comes from its own repo, [nvim](https://github.com/RyanAHayden/nvim) (cloned to `~/nvim` and stowed into `~/.config/nvim`), shared with dotfiles. It uses the theme `theme` set (see Themes).
- Zen comes from its own repo, [zen](https://github.com/RyanAHayden/zen) (cloned to `~/zen`), which dotfiles uses too, so prefs, mods, shortcuts and extensions match on both.
- Vencord's settings come from their own repo, [vencord](https://github.com/RyanAHayden/vencord) (cloned to `~/vencord` and stowed), shared with dotfiles. They turn off Discord's minimum window size so it tiles in a narrow column on the scratchpad and enable [vimcord](https://github.com/RyanAHayden/vimcord) (vim keys and an nvim look). Its `setup.sh` builds Vencord from source with vimcord in it and patches that into Discord, which it does again after a Discord update undoes it.
- Obsidian's settings come from their own repo, [obsidian](https://github.com/RyanAHayden/obsidian) (cloned to `~/obsidian`), shared with dotfiles. Its `setup.sh` merges them into the Syncthing-synced vault `~/sync/obsidian/notes`: vim mode, the Vimakase (LazyVim-style keys) and Git plugins, and Ctrl+H / Ctrl+L to jump between the file explorer and the note.
- VS Code's settings come from their own repo, [lazycode](https://github.com/RyanAHayden/lazycode) (cloned to `~/lazycode`; its setup.sh works on Linux too). That script installs VS Code and its extensions and symlinks `settings.json` / `keybindings.json` into it: VSCodeVim with LazyVim-style Space-leader keys, which-key and Ctrl+H/J/K/L pane moves.
