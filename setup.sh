#!/usr/bin/env bash
# Sets up this Mac like github.com/RyanAHayden/dotfiles (Omarchy).
# Safe to re-run. Stows with --adopt; the end lists any existing files that replaced the repo's, and how to undo it.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Ask for the password once, up front: keep sudo's ticket fresh until setup ends (it lapses after 5 minutes otherwise)
sudo -v
while kill -0 $$ 2>/dev/null; do sudo -n true; sleep 50; done 2>/dev/null &

echo "==> Homebrew packages"
command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
brew install stow tmux syncthing jq neovim ripgrep btop
# shell helpers like Omarchy: zoxide (cd), eza (ls), bat (ff previews), starship (prompt); fzf below
brew install zoxide eza bat starship
# sqlcipher writes Raycast's encrypted settings (see below)
brew install sqlcipher
# duti sets default apps (text files open in nvim, below)
brew install duti
brew install asmvik/formulae/yabai felixkratz/formulae/borders
# binds moved from skhd to Karabiner (.config/binds/bindings.conf, works in password fields): drop skhd if it's here
if brew list skhd >/dev/null 2>&1; then
	skhd --uninstall-service 2>/dev/null || true
	brew uninstall skhd
	rm -f ~/.config/skhd/skhdrc && rmdir ~/.config/skhd 2>/dev/null || true
fi
brew trust --formula felixkratz/formulae/borders
# LazyVim :checkhealth deps (search/explorer, lazygit, parser builds, snacks image/PDF/LaTeX previews)
brew install fd fzf lazygit tree-sitter-cli imagemagick ghostscript tectonic
brew install --cask kitty raycast keepassxc font-jetbrains-mono-nerd-font spotify discord alt-tab middleclick
brew install --cask karabiner-elements
# node builds the Raycast extension (npm ci below); setup opens Tailscale at login
brew install node
brew install --cask tailscale-app claude-code
# everyday tools: gh, fastfetch, lazydocker, git-lfs, cliclick (mouse/keys from scripts), rclone, pipx (yt-dlp below)
brew install gh fastfetch lazydocker git-lfs cliclick rclone pipx
git lfs install >/dev/null
pipx install yt-dlp >/dev/null 2>&1 || true
pipx install yt-dlp-tui >/dev/null 2>&1 || true
# media: VLC, HandBrake, LosslessCut
brew install --cask vlc handbrake-app losslesscut
# OpenWhispr: local dictation on Right Option, like dotfiles (set up below)
brew install --cask openwhispr
# Touch ID for sudo, inside tmux too (pam-reattach), in sudo_local so macOS updates don't reset it
brew install pam-reattach
# Rust via rustup (not brew's rust, so toolchains/components update with `rustup update`); .zprofile sources ~/.cargo/env
if [ ! -x ~/.cargo/bin/rustup ]; then
	curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path \
		--component rust-analyzer,clippy,rustfmt,rust-src
fi

echo "==> stow"
cd "$REPO"
# stow --adopt replaces repo files with ones already on the machine; compare tracked changes before and after so
# the end can list just those (not edits that were already there)
changed() { git -C "$REPO" status --porcelain -z --untracked-files=no | while IFS= read -r -d "" e; do echo "$(git -C "$REPO" hash-object "${e:3}" 2>/dev/null) ${e:3}"; done; }
before=$(changed)
stow . --adopt
adopted=$(comm -13 <(sort <<<"$before") <(changed | sort) | cut -d' ' -f2-)

echo "==> tmux plugins (no TPM)"
mkdir -p ~/.config/tmux/plugins
for p in tmux-resurrect tmux-continuum; do
	[ -d ~/.config/tmux/plugins/$p ] || git clone -q --depth 1 https://github.com/tmux-plugins/$p ~/.config/tmux/plugins/$p
done

echo "==> Zen (github.com/RyanAHayden/zen, shared with dotfiles)"
[ -d ~/zen ] || git clone -q https://github.com/RyanAHayden/zen ~/zen
~/zen/setup.sh

echo "==> Vencord (github.com/RyanAHayden/vencord, shared with dotfiles)"
# it also patches Vencord into Discord, which Discord updates undo: re-run ~/vencord/setup.sh after one
[ -d ~/vencord ] || git clone -q https://github.com/RyanAHayden/vencord ~/vencord
~/vencord/setup.sh

echo "==> nvim config (github.com/RyanAHayden/nvim, shared with dotfiles)"
[ -d ~/nvim ] || git clone -q https://github.com/RyanAHayden/nvim ~/nvim
~/nvim/setup.sh

echo "==> Obsidian (github.com/RyanAHayden/obsidian, shared with dotfiles)"
# also re-run it if a phone switches vim mode off in the synced vault
[ -d ~/obsidian ] || git clone -q https://github.com/RyanAHayden/obsidian ~/obsidian
~/obsidian/setup.sh

echo "==> VS Code (github.com/RyanAHayden/lazycode: LazyVim-style keys)"
[ -d ~/lazycode ] || git clone -q https://github.com/RyanAHayden/lazycode ~/lazycode
~/lazycode/setup.sh

echo "==> LazyVim plugins and treesitter parsers"
nvim --headless "+Lazy! sync" +qa
# parsers snacks wants for rendering images/math in docs (norg isn't in nvim-treesitter anymore)
nvim --headless -c "lua require('nvim-treesitter').install({'latex','scss','typst','vue'}):wait(300000)" -c "qa!"
echo

echo "==> yabai-helper (workspace bar, focus fixes, alt-tab, window binds), wmctl, notify-post, power-menu, bind-repeat, menu-extra, notifications, finder-trash and wallpaper-band"
# links left behind by scripts since removed from the repo (and the old notifications script, now built below)
find ~/.local/bin -maxdepth 1 -type l ! -exec test -e {} \; -delete
[ -L ~/.local/bin/notifications ] && rm ~/.local/bin/notifications
swiftc -O ~/.local/src/yabai-helper.swift -o ~/.local/bin/yabai-helper
# a fixed identity instead of the build's hash, so its Automation grant (playing Spotify, below) survives rebuilds
codesign -f -s - -i com.ryha.yabai-helper -r='designated => identifier "com.ryha.yabai-helper"' ~/.local/bin/yabai-helper 2>/dev/null
clang -O2 ~/.local/src/notify-post.c -o ~/.local/bin/notify-post
clang -O2 ~/.local/src/wmctl.c -o ~/.local/bin/wmctl
swiftc -O ~/.local/src/power-menu.swift -o ~/.local/bin/power-menu
swiftc -O ~/.local/src/night-shift.swift -o ~/.local/bin/night-shift
swiftc -O ~/.local/src/display-scale.swift -o ~/.local/bin/display-scale
swiftc -O ~/.local/src/menu-extra.swift -o ~/.local/bin/menu-extra
swiftc -O ~/.local/src/notifications.swift -o ~/.local/bin/notifications
swiftc -O ~/.local/src/bind-repeat.swift -o ~/.local/bin/bind-repeat
swiftc -O ~/.local/src/finder-trash.swift -o ~/.local/bin/finder-trash
swiftc -O ~/.local/src/wallpaper-band.swift -o ~/.local/bin/wallpaper-band
# crash-notify needs an app bundle to post notifications (ad-hoc signed; macOS asks to allow them on first run)
cn=~/.local/share/crash-notify/CrashNotify.app/Contents
mkdir -p "$cn/MacOS"
cat >"$cn/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleIdentifier</key><string>com.ryha.crash-notify</string>
	<key>CFBundleName</key><string>Crash Reports</string>
	<key>CFBundleExecutable</key><string>crash-notify</string>
	<key>CFBundlePackageType</key><string>APPL</string>
	<key>CFBundleVersion</key><string>1</string>
	<key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
swiftc -O ~/.local/src/crash-notify.swift -o "$cn/MacOS/crash-notify"
codesign -fs - ~/.local/share/crash-notify/CrashNotify.app
mkdir -p ~/.cache

echo "==> theme (.local/bin/theme: Omarchy's themes plus hypr-mac's in themes/) and wallpaper"
# hypr-mac's themes are linked in beside the cloned ones; the theme also sets dark or light mode
mkdir -p ~/.config/omarchy/themes
for d in "$REPO"/themes/*/; do
	t=~/.config/omarchy/themes/$(basename "$d")
	[ -e "$t" ] && [ ! -L "$t" ] && continue   # a clone by the same name wins
	ln -sfn "${d%/}" "$t"
done
# first run: this repo's wallpaper, which the theme then keeps as yours (themes without wallpapers bring it back)
[ -f ~/.local/state/theme/name ] || ~/.local/bin/set-wallpaper ~/.local/share/wallpapers/0-dot-hands.jpg
~/.local/bin/theme update   # fetches Omarchy's themes and re-sets the current one
[ -f ~/.local/state/theme/name ] || ~/.local/bin/theme set ryha-silver

echo "==> macOS settings"
# input (hypr/input.lua): fast repeat, flat mouse, natural scroll; three fingers = middle click only,
# four = Desktop left/right only (no Mission Control / App Exposé swipe up/down)
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
defaults write -g ApplePressAndHoldEnabled -bool false
defaults write -g com.apple.mouse.linear -bool true
defaults write -g com.apple.swipescrolldirection -bool true
for d in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
	defaults write $d Clicking -bool true
	defaults write $d TrackpadThreeFingerDrag -bool false
	defaults write $d TrackpadThreeFingerHorizSwipeGesture -int 0
	defaults write $d TrackpadThreeFingerVertSwipeGesture -int 0
	defaults write $d TrackpadFourFingerHorizSwipeGesture -int 2
	defaults write $d TrackpadFourFingerVertSwipeGesture -int 0
done
# Look up & data detectors off: a Force Click doesn't pop up the dictionary (three-finger tap is already middle click)
defaults write -g com.apple.trackpad.forceClick -bool false
defaults write com.apple.dock showMissionControlGestureEnabled -bool false
defaults write com.apple.dock showAppExposeGestureEnabled -bool false
defaults write art.ginzburg.MiddleClick fingers -int 3
defaults write art.ginzburg.MiddleClick allowMoreFingers -bool false
# Moonlight is remote desktop only (no games): 2560x1600 = the screen below the notch, which the hosts' virtual display
# matches; mode 1 = native fullscreen on its own Space (mode 0 is a fake fullscreen that covers the Space and can't be
# moved); bitrate auto-adjusted (Moonlight's 44 Mbps for 2560x1600@60), no vsync/frame pacing (latency over smoothness); mouse optimized for remote desktop (the
# "mouseacceleration" key is Moonlight's absolute mouse mode: the Mac cursor is the host's, not captured like a game); quit the app on disconnect so Sunshine's undo runs (Moonlight does that only for its quit combo; moonlight-stream does it when the stream window closes);
# capture system keys always (2), or Moonlight drops Cmd: left Cmd is then the host's Super (this Mac's SUPER binds move to right Cmd in Moonlight, see binds-apply)
m=com.moonlight-stream.Moonlight
# Moonlight calls itself a game (LSSupportsGameMode), so fullscreen streams switched on Game Mode: opt it out and
# re-sign ad hoc (no hardened runtime, so its own frameworks still load). A brew upgrade undoes it until setup runs again.
ml=/Applications/Moonlight.app
if [ -d $ml ] && [ "$(defaults read $ml/Contents/Info LSSupportsGameMode 2>/dev/null)" != 0 ]; then
	plutil -replace LSSupportsGameMode -bool NO $ml/Contents/Info.plist && codesign -f -s - $ml
fi
defaults write $m width -int 2560
defaults write $m height -int 1600
defaults write $m fps -int 60
defaults write $m autoadjustbitrate -int 1
defaults write $m bitrate -int 44000
defaults write $m windowmode -int 1
defaults write $m vsync -int 0
defaults write $m framepacing -int 0
defaults write $m mouseacceleration -int 1
defaults write $m gamepadmouse -int 0
defaults write $m quitAppAfter -int 1
defaults write $m capturesyskeys -int 2
# Spaces / Dock / menu bar (native menu bar, always shown)
defaults write com.apple.dock mru-spaces -bool false
defaults write com.apple.dock autohide -bool true
# no Dock: macOS can't turn it off (it also runs Spaces/Mission Control, and yabai's scripting addition lives in it),
# so it autohides with a ~17-minute reveal delay and holds no apps
defaults write com.apple.dock autohide-delay -float 1000
# an app bouncing its icon (launch or attention) slides a hidden Dock into view; with bouncing off nothing makes it
defaults write com.apple.dock no-bouncing -bool true
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock persistent-apps -array
defaults write com.apple.dock persistent-others -array
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock expose-group-apps -bool true
# no hot corners (bottom-right is Quick Note by default)
for c in tl tr bl br; do
	defaults write com.apple.dock wvous-$c-corner -int 1
	defaults write com.apple.dock wvous-$c-modifier -int 0
done
# yabai tiles: no Sequoia drag-to-edge tiling or Option-drag tiling, and clicking the wallpaper doesn't hide every window
defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool false
defaults write com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false
defaults write com.apple.WindowManager EnableTilingOptionAccelerator -bool false
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
defaults write com.apple.spaces spans-displays -bool false
defaults write -g _HIHideMenuBar -bool false
defaults write -g NSWindowShouldDragOnGesture -bool true
defaults write -g NSAutomaticWindowAnimationsEnabled -bool false
# no system sounds: alert beeps muted, no UI sound effects (Trash, screenshots), no volume-change pop, no startup chime
osascript -e 'set volume alert volume 0'
defaults write -g com.apple.sound.beep.volume -float 0
defaults write -g com.apple.sound.uiaudio.enabled -int 0
defaults write -g com.apple.sound.beep.feedback -int 0
sudo nvram StartupMute=%01
# restart/log out doesn't reopen the apps that were running (a stray `open file.txt` brought TextEdit back every login)
defaults write com.apple.loginwindow TALLogoutSavesState -bool false
defaults write com.apple.loginwindow LoginwindowLaunchesRelaunchApps -bool false
# ...but `System Events to restart` (the power menu) ignores those and still saves + relaunches the running apps,
# so empty the saved list and lock the file (power-reopen-apps.sh unlocks it when turned back on)
relaunch=~/Library/Preferences/ByHost/com.apple.loginwindow.$(ioreg -rd1 -c IOPlatformExpertDevice | awk -F'"' '/IOPlatformUUID/{print $4}').plist
[ -e "$relaunch" ] && chflags nouchg "$relaunch"
defaults -currentHost write com.apple.loginwindow TALAppsToRelaunchAtLogin -array
chflags uchg "$relaunch"
# Spotify's own "open at login" (its StartUpHelper login item); prefs only exist after its first launch
spotify_prefs=~/Library/Application\ Support/Spotify/prefs
if [ -f "$spotify_prefs" ]; then
	sed -i '' '/^app.autostart-mode=/d' "$spotify_prefs"
	echo 'app.autostart-mode="off"' >>"$spotify_prefs"
fi
# Tailscale: plain menu-bar menu instead of the windowed UI (copying an IP opened a floating window that stole
# focus, and closing it stopped Tailscale). Undocumented key, found in the app binary.
defaults write io.tailscale.ipn.macsys WindowedUIDisabled -bool true
# Finder: list view by default, in folders and search/Recents. Folders that remember their own view
# (a .DS_Store) override the default, so clear those (not the Desktop's, which holds icon positions).
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
defaults write com.apple.finder FXPreferredSearchViewStyle -string Nlsv
find "$HOME" -name .DS_Store -not -path "$HOME/Library/*" -not -path "$HOME/Desktop/.DS_Store" -delete 2>/dev/null || true
rm -f /Applications/.DS_Store
# Open and Save dialogs in list view too (2 = list)
defaults write -g NSNavPanelFileListModeForOpenMode2 -int 2
defaults write -g NSNavPanelFileListModeForSaveMode2 -int 2
# Trash pinned to the top of the sidebar Favorites (restarts Finder)
~/.local/bin/finder-trash
# darker dark mode: neutral (untinted) window backgrounds
defaults write -g AppleReduceDesktopTinting -bool true
# Pitch-black menu bar: macOS 15 has no menu bar colour setting; with Reduce transparency on it's solid grey,
# with it off it shows the wallpaper, whose top edge is black. (Menus, sidebars and the Dock go translucent too.)
defaults write com.apple.universalaccess reduceTransparency -bool false 2>/dev/null ||
	echo "  (couldn't turn off Reduce transparency - do it in Accessibility > Display, or give the terminal Full Disk Access)"
# ctrl+alt+cmd+1..9,0 -> Desktop 1..10 (yabai-helper's workspace binds press these while SIP is on). Not macOS's ctrl+N: Ctrl is real
# in terminals, so ctrl+3 there switched Desktops
codes=(18 19 20 21 23 22 26 28 25 29)
for i in 1 2 3 4 5 6 7 8 9 10; do
	defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add $((117 + i)) \
		"<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>$((48 + i % 10))</integer><integer>${codes[$((i - 1))]}</integer><integer>1835008</integer></array><key>type</key><string>standard</string></dict></dict>"
done
# SUPER is left Cmd (Karabiner): free cmd+space for Raycast, and move screenshots off cmd+shift+3/4/5
# (SUPER+shift+N moves windows) to ctrl+shift+3/4/5, ctrl+option+shift+3/4 = to clipboard
hotkey() { # id enabled ascii keycode modmask
	defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" \
		"<dict><key>enabled</key><$2/><key>value</key><dict><key>parameters</key><array><integer>$3</integer><integer>$4</integer><integer>$5</integer></array><key>type</key><string>standard</string></dict></dict>"
}
hotkey 64 false 32 49 1048576
# Cmd+Option+Space (Finder search window) is SUPER+Alt+Space (Dictation)
hotkey 65 false 32 49 1572864
# Ctrl+Space / Ctrl+Option+Space (switch input source) are the tmux prefix / nvim completion
hotkey 60 false 32 49 262144
hotkey 61 false 32 49 786432
# fn/Globe alone does nothing (fn+h/j/k/l are arrows via Karabiner; it kept popping the emoji picker - use Raycast)
defaults write com.apple.HIToolbox AppleFnUsageType -int 0
# Raycast toggles itself on its own hotkey (a bind could only open it): cmd+space (49 = space)
defaults write com.raycast.macos raycastGlobalHotkey -string "Command-49"
hotkey 28 true 51 20 393216
hotkey 29 true 51 20 917504
hotkey 30 true 52 21 393216
hotkey 31 true 52 21 917504
hotkey 184 true 53 23 393216
# Ctrl+arrows are word jump in apps (Karabiner) and the shell: no Mission Control / App Exposé (32-35) or
# Desktop left/right (79-82) on them. yabai-helper resolves prev/next to a Desktop number, so its SIP-on fallback uses ctrl+alt+cmd+N
hotkey 32 false 65535 126 8650752
hotkey 33 false 65535 125 8650752
hotkey 34 false 65535 126 8781824
hotkey 35 false 65535 125 8781824
hotkey 79 false 65535 123 8650752
hotkey 80 false 65535 123 8781824
hotkey 81 false 65535 124 8650752
hotkey 82 false 65535 124 8781824
# no Ctrl+F1..F8 keyboard navigation (keyboard access, focus menu bar / Dock / window / toolbar / floating window,
# tab movement, status menus)
fkeys=(12:122 7:120 8:99 9:118 10:96 11:97 13:98 57:100)
for f in "${fkeys[@]}"; do hotkey "${f%%:*}" false 65535 "${f#*:}" 8650752; done
# Fn+Ctrl(+Shift/Option)+arrows (Window > Move & Resize tiling; Fn+H/J/K/L are arrows) go to an unreachable
# Cmd+Option+Ctrl+Shift+F20 (an empty shortcut doesn't override them)
f20=$(printf '\xef\x9c\x97')
for i in Left Right Top Bottom "Left & Right" "Left & Quarters" "Right & Left" "Right & Quarters" \
	"Top & Bottom" "Top & Quarters" "Bottom & Top" "Bottom & Quarters"; do
	defaults write -g NSUserKeyEquivalents -dict-add $'\033Window\033Move & Resize\033'"$i" -string "@~^\$$f20"
done
# Function keys stay normal with Fn held: no Show Desktop on F11 / Shift+F11 (36/37, macOS defaults, so not in the
# saved list until overridden), and no leftover Dashboard on F12 / Shift+F12 (62/63)
hotkey 36 false 65535 103 8388608
hotkey 37 false 65535 103 8519680
hotkey 62 false 65535 111 8388608
hotkey 63 false 65535 111 8519680
# Sound and Bluetooth in the menu bar (always), so SUPER+Ctrl+S / SUPER+Ctrl+B can open their panels
defaults -currentHost write com.apple.controlcenter Sound -int 18
defaults -currentHost write com.apple.controlcenter Bluetooth -int 18
# macOS Dictation on, started by the hidden F19 key (keycode 80, no modifiers), which SUPER+Alt+Space sends
# (bindings.conf): there's no command or AppleScript to start Dictation, only its keyboard shortcut
defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 1
defaults write com.apple.assistant.support "Dictation Enabled" -bool true
hotkey 164 true 65535 80 0
# skip the one-time "Do you want to enable Dictation?" prompt
defaults write com.apple.speech.recognition.AppleSpeechRecognition.prefs DictationIMIntroMessagePresented -bool true
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
# F4 (Spotlight) / F5 (Dictation) -> keyboard brightness down/up, F3 (Mission Control, either usage it sends) -> bare
# F20 (unbound), reapplied at login by a LaunchAgent. Karabiner (fn_function_keys in karabiner.json) does the same for
# the built-in keyboard it grabs, with F3 = full-screen screenshot to a file (Ctrl+Shift+3)
fnmap='{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0xC0000029F,"HIDKeyboardModifierMappingDst":0x70000006F},{"HIDKeyboardModifierMappingSrc":0xFF0100000010,"HIDKeyboardModifierMappingDst":0x70000006F},{"HIDKeyboardModifierMappingSrc":0xC00000221,"HIDKeyboardModifierMappingDst":0xFF00000009},{"HIDKeyboardModifierMappingSrc":0xC000000CF,"HIDKeyboardModifierMappingDst":0xFF00000008}]}'
# The built-in keyboard also gets Caps Lock -> left Ctrl, for the moments Karabiner isn't grabbing it (it lets go at
# system_will_sleep and grabs again ~1s after wake): a Caps Lock press then, e.g. to wake the Mac, turned real caps lock
# on. Karabiner reads the raw key under this mapping, so it still sees caps_lock. Not on every keyboard: on Karabiner's
# virtual one it would turn SUPER+Caps Lock's caps_lock back into Ctrl. Its own caps lock flag is cleared too: while grabbed
# it can stay stuck on, and every time Karabiner let go at sleep that turned real caps lock back on
capsmap="${fnmap%]\}},{\"HIDKeyboardModifierMappingSrc\":0x700000039,\"HIDKeyboardModifierMappingDst\":0x7000000E0}]}"
builtin='{"Built-In":1,"PrimaryUsagePage":1,"PrimaryUsage":6}'
hidutil property --set "$fnmap" >/dev/null
hidutil property --matching "$builtin" --set "$capsmap" >/dev/null
hidutil property --matching "$builtin" --set '{"HIDCapsLockState":0}' >/dev/null
cat >~/Library/LaunchAgents/com.ryha.keyboard-brightness-keys.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key><string>com.ryha.keyboard-brightness-keys</string>
	<key>ProgramArguments</key>
	<array><string>/bin/sh</string><string>-c</string><string>/usr/bin/hidutil property --set '$fnmap'; /usr/bin/hidutil property --matching '$builtin' --set '$capsmap'; /usr/bin/hidutil property --matching '$builtin' --set '{"HIDCapsLockState":0}'</string></array>
	<key>RunAtLoad</key><true/>
</dict>
</plist>
PLIST
# yabai-helper (.local/src/yabai-helper.swift): workspace bar, mouse follows focus, focus after close, alt-tab
cat >~/Library/LaunchAgents/com.ryha.yabai-helper.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key><string>com.ryha.yabai-helper</string>
	<key>ProgramArguments</key><array><string>$HOME/.local/bin/yabai-helper</string></array>
	<key>RunAtLoad</key><true/>
	<key>KeepAlive</key><true/>
</dict>
</plist>
PLIST
launchctl bootout gui/$UID/com.ryha.yabai-helper 2>/dev/null || true
launchctl bootstrap gui/$UID ~/Library/LaunchAgents/com.ryha.yabai-helper.plist
# the old lid-sleep-watcher agent; yabai-helper blanks the screen on lid close now
launchctl bootout gui/$UID/com.ryha.lid-sleep-watcher 2>/dev/null || true
rm -f ~/Library/LaunchAgents/com.ryha.lid-sleep-watcher.plist
# Crash notifications instead of macOS's "quit unexpectedly" dialog (.local/src/crash-notify.swift); reports are
# still written to ~/Library/Logs/DiagnosticReports
defaults write com.apple.CrashReporter DialogType none
# ReportCrash only reads DialogType when it starts, so restart it or the dialog keeps showing until the next login
launchctl kickstart -k gui/$(id -u)/com.apple.ReportCrash
cat >~/Library/LaunchAgents/com.ryha.crash-notify.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key><string>com.ryha.crash-notify</string>
	<key>ProgramArguments</key><array><string>$HOME/.local/share/crash-notify/CrashNotify.app/Contents/MacOS/crash-notify</string></array>
	<key>RunAtLoad</key><true/>
	<key>KeepAlive</key><true/>
</dict>
</plist>
PLIST
launchctl bootout gui/$UID/com.ryha.crash-notify 2>/dev/null || true
launchctl bootstrap gui/$UID ~/Library/LaunchAgents/com.ryha.crash-notify.plist
# Default menu bar icon spacing (it was tightened to fit the old right-side workspace bar next to the notch)
defaults -currentHost delete -globalDomain NSStatusItemSpacing 2>/dev/null || true
defaults -currentHost delete -globalDomain NSStatusItemSelectionPadding 2>/dev/null || true
raydb="$HOME/Library/Application Support/com.raycast.macos/raycast-enc.sqlite"
# Raycast makes its settings database (written below) on first launch, so launch it once on a fresh Mac
if [ ! -f "$raydb" ]; then
	open -ga Raycast
	for _ in $(seq 30); do [ -f "$raydb" ] && break; sleep 1; done
	sleep 3
fi
# hide menu bar icons: AltTab, MiddleClick, Raycast, Spotlight (quit apps first or they overwrite this)
for a in AltTab MiddleClick Raycast; do osascript -e "quit app \"$a\"" 2>/dev/null || true; done
sleep 2
defaults write com.lwouis.alt-tab-macos menubarIconShown -string false
defaults write com.lwouis.alt-tab-macos "NSStatusItem Visible Item-0" -bool false
# AltTab takes over Cmd+Tab = SUPER+Tab (it turns off the macOS app switcher while it holds that shortcut). AltTab 11
# stores shortcuts as archived objects and drops plain strings, but converts strings when upgrading settings from
# before 10.4, so write them as strings and mark the settings that old (AltTab is quit here; it converts on launch).
if ! defaults read com.lwouis.alt-tab-macos holdShortcut 2>/dev/null | grep -q 'U2318'; then
	defaults write com.lwouis.alt-tab-macos holdShortcut -string "⌘"
	defaults write com.lwouis.alt-tab-macos nextWindowShortcut -string "⇥"
	defaults write com.lwouis.alt-tab-macos preferencesVersion -string "10.4.0"
fi
# while it's open, S minimizes/restores the selected window (W closes it and Q quits its app, AltTab's defaults) and the switcher stays
# open, and / is search (AltTab's default search key is S, and search mode keeps the switcher open after releasing
# Cmd). Karabiner lets Cmd+S/W/Q// through to it then, and sends Cmd+M as Cmd+S. Written archived: SRShortcuts for
# keyCode 1 ("s") and 44 ("/"), the shape AltTab saves itself
defaults write com.lwouis.alt-tab-macos minDeminWindowShortcut -dict string S secureData -data \
	62706c6973743030d40102030405061e215924617263686976657258246f626a656374735424746f70582476657273696f6e5f100f4e534b657965644172636869766572a607081516171855246e756c6cd6090a0b0c0d0e0f10111213145624636c6173735a636861726163746572735f101b6368617261637465727349676e6f72696e674d6f64696669657273576b6579436f64655d6d6f646966696572466c6167735776657273696f6e800580048004800280038003100110005173d2191a1b1c5824636c61737365735a24636c6173736e616d65a21c1d5a535253686f7274637574584e534f626a656374d11f2054726f6f74800112000186a008111b242932444b515e65708e96a4acaeb0b2b4b6b8babcbec3ccd7dae5eef1f6f800000000000001010000000000000022000000000000000000000000000000fd
defaults write com.lwouis.alt-tab-macos searchShortcut -dict string / secureData -data \
	62706c6973743030d40102030405061e215924617263686976657258246f626a656374735424746f70582476657273696f6e5f100f4e534b657965644172636869766572a607081516171855246e756c6cd6090a0b0c0d0e0f10111213145624636c6173735a636861726163746572735f101b6368617261637465727349676e6f72696e674d6f64696669657273576b6579436f64655d6d6f646966696572466c6167735776657273696f6e800580048004800280038003102c1000512fd2191a1b1c5824636c61737365735a24636c6173736e616d65a21c1d5a535253686f7274637574584e534f626a656374d11f2054726f6f74800112000186a008111b242932444b515e65708e96a4acaeb0b2b4b6b8babcbec3ccd7dae5eef1f6f800000000000001010000000000000022000000000000000000000000000000fd
defaults write art.ginzburg.MiddleClick "NSStatusItem Visible Item-0" -bool false
defaults write com.raycast.macos "NSStatusItem Visible raycastIcon" -bool false
defaults write com.raycast.macos showGettingStartedLink -bool false
# minimal Raycast: compact window (no suggestions until you type), no favorites, and the deeplinks the binds use
# run without a "Request to run" prompt
defaults write com.raycast.macos raycastPreferredWindowMode -string compact
defaults write com.raycast.macos showFavoritesInCompactMode -bool false
# reopening Raycast always lands on root search (Pop to Root Search: Immediately), never inside a command like
# clipboard history
defaults write com.raycast.macos popToRootTimeout -int 0
defaults write com.raycast.macos alwaysAllowCommandDeeplinking -dict-add builtin_command_clipboardHistory -bool true
defaults write com.raycast.macos alwaysAllowCommandDeeplinking -dict-add builtin_command_searchEmoji -bool true
# AI, upsells (Pro, affiliate, Wrapped, Store), Notes, Focus, Teams, MCP, Calendar, Translate, Window Management
# etc. turned off, and the script folder added: .config/raycast/settings.sql, made by turning them off in Settings and
# dumping raycastConfiguration. Raycast's database is SQLCipher, keyed by sha256(keychain key + a salt in the app).
# @SCRIPTS@ in it is the script folder, in this repo wherever it's cloned.
if raykey=$(security find-generic-password -s Raycast -a database_key -w 2>/dev/null) && [ -f "$raydb" ]; then
	raykey=$(printf '%s' "${raykey}yvkwWXzxPPBAqY2tmaKrB*DvYjjMaeEf" | shasum -a 256 | cut -d' ' -f1)
	{ echo "PRAGMA key = '$raykey';"; sed "s|@SCRIPTS@|$REPO/.config/raycast/scripts|" "$REPO/.config/raycast/settings.sql"; } |
		"$(brew --prefix sqlcipher)/bin/sqlcipher" "$raydb" >/dev/null
else
	echo "  (Raycast hasn't made its database yet - open it once, then re-run setup for its settings)"
fi
defaults -currentHost write com.apple.Spotlight MenuItemHidden -int 1
killall Dock SystemUIServer 2>/dev/null || true
# SIP off (see README): grant kitty/Terminal every permission in the TCC databases, drop the privacy
# indicator dots (systemstatusd draws them), and let yabai load its scripting addition without a password
sip_off=false
csrutil status | grep -q disabled && sip_off=true
if $sip_off; then
	echo "==> SIP is off: TCC grants, no privacy dots, yabai scripting addition (sudo)"
	csreq_hex() { codesign -d -r- "$1" 2>/dev/null | sed -n 's/^\(# \)\{0,1\}designated => //p' | csreq -r- -b /dev/stdout | xxd -p | tr -d '\n'; }
	tcc_grant() { # db service client(bundle-id, or path for a bare binary) app-or-binary-path [client_type: 0 bundle, 1 path]
		sudo sqlite3 "$1" "INSERT OR REPLACE INTO access (service,client,client_type,auth_value,auth_reason,auth_version,csreq,flags,last_modified)
			VALUES ('$2','$3',${5:-0},2,3,1,X'$(csreq_hex "$4")',0,CAST(strftime('%s','now') AS INTEGER));"
	}
	tcc_automation() { # client app-or-binary-path [client_type 0 bundle/1 path] [target-bundle-id target-path]: let it send
		# Apple Events to the target without the "wants to control" prompt (default: System Events, for osascript below)
		local tid=${4:-com.apple.systemevents} tpath=${5:-/System/Library/CoreServices/System Events.app}
		sqlite3 "$userdb" "INSERT OR REPLACE INTO access (service,client,client_type,auth_value,auth_reason,auth_version,csreq,flags,
			indirect_object_identifier_type,indirect_object_identifier,indirect_object_code_identity,last_modified)
			VALUES ('kTCCServiceAppleEvents','$1',${3:-0},2,3,1,X'$(csreq_hex "$2")',0,0,'$tid',X'$(csreq_hex "$tpath")',
			CAST(strftime('%s','now') AS INTEGER));"
	}
	sysdb="/Library/Application Support/com.apple.TCC/TCC.db"
	userdb="$HOME/Library/Application Support/com.apple.TCC/TCC.db"
	for app in "net.kovidgoyal.kitty:/Applications/kitty.app" "com.apple.Terminal:/System/Applications/Utilities/Terminal.app"; do
		id=${app%%:*} path=${app#*:}
		for svc in SystemPolicyAllFiles Accessibility ListenEvent PostEvent ScreenCapture SystemPolicyAppBundles DeveloperTool; do
			tcc_grant "$sysdb" "kTCCService$svc" "$id" "$path"
		done
		for svc in SystemPolicyAppData SystemPolicyDocumentsFolder SystemPolicyDesktopFolder SystemPolicyDownloadsFolder \
			SystemPolicyNetworkVolumes SystemPolicyRemovableVolumes; do
			tcc_grant "$userdb" "kTCCService$svc" "$id" "$path"
		done
		tcc_automation "$id" "$path"
	done
	# everything else that would otherwise prompt or need switching on by hand
	yabai_bin=$(readlink -f "$(command -v yabai)")
	tcc_grant "$sysdb" kTCCServiceAccessibility "$yabai_bin" "$yabai_bin" 1
	# binds run from Karabiner-Console-User-Server, so it's what macOS asks about: Accessibility (menu-extra and
	# notifications, power-menu's key tap), posting keys (notifications) and scripting System Events and Finder
	kcus=org.pqrs.Karabiner-Console-User-Server
	kcus_app="/Library/Application Support/org.pqrs/Karabiner-Elements/Karabiner-Console-User-Server.app"
	for svc in Accessibility PostEvent; do
		tcc_grant "$sysdb" "kTCCService$svc" $kcus "$kcus_app"
	done
	tcc_automation $kcus "$kcus_app"
	tcc_automation $kcus "$kcus_app" 0 com.apple.finder /System/Library/CoreServices/Finder.app
	# Raycast runs the theme script (Switch Theme), whose osascript flips dark/light mode through System Events, and
	# Set Wallpaper's Add Wallpaper Image reads the Finder selection
	tcc_automation com.raycast.macos /Applications/Raycast.app
	# OpenWhispr: microphone, Right Option (Input Monitoring) and pasting the text (Accessibility)
	tcc_grant "$sysdb" kTCCServiceAccessibility com.gizmolabs.openwhispr /Applications/OpenWhispr.app
	tcc_grant "$sysdb" kTCCServiceListenEvent com.gizmolabs.openwhispr /Applications/OpenWhispr.app
	tcc_grant "$userdb" kTCCServiceMicrophone com.gizmolabs.openwhispr /Applications/OpenWhispr.app
	tcc_automation com.raycast.macos /Applications/Raycast.app 0 com.apple.finder /System/Library/CoreServices/Finder.app
	# yabai-helper swaps Music for Spotify and tells Spotify to play
	tcc_automation ~/.local/bin/yabai-helper ~/.local/bin/yabai-helper 1 com.spotify.client /Applications/Spotify.app
	for svc in Accessibility ScreenCapture; do
		tcc_grant "$sysdb" "kTCCService$svc" com.lwouis.alt-tab-macos /Applications/AltTab.app
	done
	tcc_grant "$sysdb" kTCCServiceAccessibility art.ginzburg.MiddleClick /Applications/MiddleClick.app
	# lumen takes the system keys for the host (Cmd+Tab, Cmd+Q...); its ad hoc signature changes with every version, so
	# re-run setup after updating it
	if [ -d /Applications/lumen.app ]; then
		tcc_grant "$sysdb" kTCCServiceAccessibility dev.lumen.desktop /Applications/lumen.app
	fi
	# Karabiner needs Input Monitoring or it never grabs the keyboard (no SUPER, caps lock stays caps lock)
	tcc_grant "$sysdb" kTCCServiceListenEvent org.pqrs.Karabiner-Core-Service \
		"/Library/Application Support/org.pqrs/Karabiner-Elements/Karabiner-Core-Service.app"
	sudo killall tccd 2>/dev/null || true
	launchctl disable "gui/$(id -u)/com.apple.systemstatusd"
	launchctl bootout "gui/$(id -u)/com.apple.systemstatusd" 2>/dev/null || true
	# the hash pins the rule (and the yabai grant above) to this binary, so re-run setup after upgrading them
	echo "$(whoami) ALL=(root) NOPASSWD: sha256:$(shasum -a 256 "$(readlink -f "$(command -v yabai)")" | cut -d' ' -f1) $(command -v yabai) --load-sa" |
		sudo tee /private/etc/sudoers.d/yabai >/dev/null
	sudo chmod 440 /private/etc/sudoers.d/yabai
	nvram boot-args 2>/dev/null | grep -q arm64e_preview_abi || {
		sudo nvram boot-args=-arm64e_preview_abi
		echo "  (set boot-args for the scripting addition - reboot, then re-run setup)"
	}
fi
# no automatic macOS updates (a new major breaks the yabai scripting addition until yabai catches up);
# still check, and keep Rapid Security Responses / XProtect data. Update by hand in System Settings.
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool true
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool true
sudo_local="auth       optional       /opt/homebrew/lib/pam/pam_reattach.so ignore_ssh
auth       sufficient     pam_tid.so"
[ "$(cat /etc/pam.d/sudo_local 2>/dev/null)" = "$sudo_local" ] || echo "$sudo_local" | sudo tee /etc/pam.d/sudo_local >/dev/null
# "Keep Awake With Lid Closed" (.config/raycast/scripts/power-lid-sleep.sh) flips sleep without a password
echo "$(whoami) ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1" |
	sudo tee /private/etc/sudoers.d/pmset >/dev/null
sudo chmod 440 /private/etc/sudoers.d/pmset
# AltTab: stop Sequoia's monthly "bypass the private window picker" screen recording prompt
# (replayd's container is App Data, so this needs the terminal to have Full Disk Access)
defaults write ~/Library/Group\ Containers/group.com.apple.replayd/ScreenCaptureApprovals \
	/Applications/AltTab.app/Contents/MacOS/AltTab -date "3024-01-01 00:00:00 +0000" 2>/dev/null ||
	echo "  (couldn't silence AltTab's screen recording prompt - give the terminal Full Disk Access and re-run)"

# list Terminal under Privacy & Security > Developer Tools (kitty is added there with the + button)
spctl developer-mode enable-terminal 2>/dev/null || true

echo "==> dictation: OpenWhispr (Right Option: tap to start, tap to stop), local models like dotfiles"
# the app reads DICTATION_KEY etc. from .env before anything else; openwhispr-seed writes the rest (wizard done, local
# models, Right Option) into its Local Storage once, before its first start
ow_dir=~/Library/Application\ Support/open-whispr
mkdir -p "$ow_dir"
if [ ! -e "$ow_dir/.env" ]; then
	cat >"$ow_dir/.env" <<'EOF'
# OpenWhispr Environment Variables
LOCAL_TRANSCRIPTION_PROVIDER=nvidia
PARAKEET_MODEL=parakeet-tdt-0.6b-v3
DICTATION_LANGUAGE=auto
CLEANUP_PROVIDER=local
LOCAL_CLEANUP_MODEL=openwhispr-text-edit-4b-v1-q4_k_m
DICTATION_KEY=RightOption
ACTIVATION_MODE=tap
FLOATING_ICON_AUTO_HIDE=true
PANEL_START_POSITION=center
START_MINIMIZED=true
EOF
fi
# Parakeet v3 as the app's CoreML (Neural Engine) bundle + the 4B cleanup model, so the first dictation needs no
# download (not Ribbon 1: its CoreML build drops whole stretches of speech)
~/.local/bin/openwhispr-models parakeet-tdt-0.6b-v3 openwhispr-text-edit-4b-v1-q4_k_m ||
	echo "  OpenWhispr: model download failed; run openwhispr-models parakeet-tdt-0.6b-v3 openwhispr-text-edit-4b-v1-q4_k_m"
~/.local/bin/openwhispr-seed || echo "  OpenWhispr was running: quit it and run openwhispr-seed"

echo "==> services and login items"
yabai --start-service 2>/dev/null || yabai --restart-service
# binds: bindings.conf -> Karabiner rule now, and again whenever it's saved (Karabiner reloads its config itself)
~/.local/bin/binds-apply
cat >~/Library/LaunchAgents/com.ryha.binds.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key><string>com.ryha.binds</string>
	<key>ProgramArguments</key><array><string>$HOME/.local/bin/binds-apply</string></array>
	<key>WatchPaths</key><array><string>$HOME/.config/binds</string></array>
</dict>
</plist>
PLIST
launchctl bootout gui/$UID/com.ryha.binds 2>/dev/null || true
launchctl bootstrap gui/$UID ~/Library/LaunchAgents/com.ryha.binds.plist
brew services start borders 2>/dev/null || brew services restart borders
brew services start syncthing
# "Fix Keyboard" app (Raycast/Spotlight): runs ~/.local/bin/fixkeys to reapply the binds and restart Karabiner
mkdir -p ~/Applications
osacompile -o ~/Applications/Fix\ Keyboard.app -e "do shell script \"$HOME/.local/bin/fixkeys\"" 2>/dev/null
# "Nvim" app (~/Applications): opens files in nvim in a new kitty window (.local/bin/term); the default for text and code files, so
# Finder, `open` and Raycast never use TextEdit (RTF still opens in TextEdit)
osacompile -o ~/Applications/Nvim.app -e "on open fs
	set args to \"\"
	repeat with f in fs
		set args to args & \" \" & quoted form of POSIX path of f
	end repeat
	do shell script \"$HOME/.local/bin/term $(command -v nvim)\" & args
end open
on run
	do shell script \"$HOME/.local/bin/term $(command -v nvim)\"
end run" 2>/dev/null
plist=~/Applications/Nvim.app/Contents/Info.plist
plutil -replace CFBundleIdentifier -string com.ryha.nvim "$plist"
plutil -replace CFBundleDocumentTypes -json '[{"CFBundleTypeRole":"Editor","LSHandlerRank":"Alternate","LSItemContentTypes":["public.text","public.data"]}]' "$plist"
codesign -f -s - ~/Applications/Nvim.app 2>/dev/null
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f ~/Applications/Nvim.app
for t in public.plain-text public.utf8-plain-text public.text public.source-code public.script public.shell-script \
	public.json public.xml public.yaml net.daringfireball.markdown public.comma-separated-values-text public.log \
	public.python-script public.ruby-script public.perl-script public.c-source public.c-header public.swift-source \
	com.netscape.javascript-source public.css; do
	duti -s com.ryha.nvim "$t" all 2>/dev/null
done
for e in txt md markdown log conf cfg ini toml yaml yml json jsonc lua sh bash zsh fish py rb js ts tsx jsx css scss \
	xml csv tsv env gitignore gitconfig vim swift c h cpp rs go java kt sql tex typ nix; do
	duti -s com.ryha.nvim ".$e" all 2>/dev/null
done
# Zen (github.com/RyanAHayden/zen) is the default browser; macOS asks once to confirm the http/https switch
duti -s app.zen-browser.zen http 2>/dev/null
duti -s app.zen-browser.zen https 2>/dev/null
for t in public.html public.xhtml; do
	duti -s app.zen-browser.zen "$t" all 2>/dev/null
done
if $sip_off; then
	# yabairc loads the scripting addition now that sudo -n works; then create Desktops up to 12 (1-9, 10 on 0, 11 = scratchpad on SUPER+S, 12 = SUPER+M parking)
	yabai --restart-service
	sleep 2
	# yabai >= 7.1.16 builds the SA loader with arm64e PAC ABI v1 but Sequoia's Dock is v0, so injection fails
	# ("could not spawn remote thread"): flip the loader back to v0 and ad-hoc re-sign (asmvik/yabai#2686)
	if ! sudo -n yabai --load-sa 2>/dev/null; then
		loader=/Library/ScriptingAdditions/yabai.osax/Contents/MacOS/loader
		read -r arch off <<<"$(otool -f "$loader" | awk '/architecture/{i=$2} /capabilities 0x81/{f=1} f&&/offset/{print i, $2; exit}')"
		if [ -n "$off" ]; then
			printf '\x80' | sudo dd of="$loader" bs=1 seek=$((8 + arch * 20 + 4)) count=1 conv=notrunc 2>/dev/null
			printf '\x80' | sudo dd of="$loader" bs=1 seek=$((off + 11)) count=1 conv=notrunc 2>/dev/null
			sudo codesign -f -s - "$loader" >/dev/null 2>&1
		fi
		sudo -n yabai --load-sa || echo "  (yabai scripting addition still failing to load)"
	fi
	while [ "$(yabai -m query --spaces --display | jq length)" -lt 12 ]; do yabai -m space --create || break; done
fi
open -a Karabiner-Elements   # first launch activates its keyboard driver (approve it, see below)
for a in AltTab MiddleClick Raycast Tailscale OpenWhispr; do
	open -a "$a"
	osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"/Applications/$a.app\", hidden:true}" >/dev/null 2>&1 || true
done

echo "==> Raycast extension: Omarchy Themes (raycast-extension: Switch Theme, Install Theme)"
# ray develop is how Raycast imports a local extension, and it stays installed after; it keeps watching for changes,
# so stop it once the build is in
(cd "$REPO/raycast-extension" && npm ci --silent)
raylog=$(mktemp)
(cd "$REPO/raycast-extension" && npx ray develop -I >"$raylog" 2>&1 &)
for _ in $(seq 120); do grep -qE "ready|error" "$raylog" && break; sleep 0.5; done
pkill -f "ray develop" || true
grep -q ready "$raylog" || { echo "  ray develop didn't finish:"; sed 's/^/  /' "$raylog"; }
rm -f "$raylog"
# SUPER+CTRL+SHIFT+Space opens Switch Theme by deeplink; don't ask each time
defaults write com.raycast.macos alwaysAllowCommandDeeplinking -dict-add "extension_hypr-mac-theme.switch-theme__dev" -bool true

if [ -n "$adopted" ]; then
	echo
	echo "==> stow pulled these existing files into $REPO (yours replaced the repo's, see git diff):"
	sed 's/^/  /' <<<"$adopted"
	echo "  keep the repo's: git -C $REPO checkout --$(while read -r f; do printf ' %q' "$f"; done <<<"$adopted")"
fi

cat <<'EOF'

Done.
Manual steps:
  1. Privacy & Security > Accessibility: allow yabai, Karabiner-Console-User-Server (it runs the binds), AltTab,
     MiddleClick (+ Screen Recording for AltTab), then: yabai --restart-service
     SIP on only (with SIP off setup grants these and makes the Desktops itself):
     kitty and Terminal get everything, so nothing run in them prompts: turn both on in Full Disk Access
     (covers "access data from other apps"), Accessibility, Input Monitoring, Screen & System Audio Recording,
     App Management and Developer Tools; then re-run this script from kitty so the AltTab fix above is written
     SIP on only: OpenWhispr asks for Microphone, Accessibility and Input Monitoring on the first Right Option press
  2. Open Karabiner-Elements: allow its driver extension (General > Login Items & Extensions) and Input Monitoring
     for Karabiner-Core-Service (SIP off: done above). Until then no binds, Ctrl shortcuts or Caps Lock -> Ctrl
  3. SIP on only: Mission Control (open -a "Mission Control"): add Desktops until there are 12 (11 = scratchpad, 12 = SUPER+M parking)
  4. Log out and back in (key repeat, trackpad)
  5. Syncthing: http://127.0.0.1:8384
EOF
