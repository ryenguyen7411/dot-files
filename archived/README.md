# Archived

Retired tools and configs, not installed by `make install`.

- `tools/`: `jump-desktop` (Spaces switcher + watcher; replaced by Vorssaint), `clean-url`, `imgcopy`,
  `shottr-upload`, `shottr-optimize`. Move a file back into `tools/` and add it to `SWIFT_TOOLS` / `SCRIPT_TOOLS`
  in the Makefile to use it again (`jump-desktop` also needs its `-Info.plist` rule and a codesign step).
- `raycast/`: Raycast wrappers for `clean-url`, `shottr-optimize`, `shottr-upload`.
- `launchd/com.colorye.jump-desktop.plist`: LaunchAgent for `jump-desktop --watch`. Copy it to
  `~/Library/LaunchAgents/` with `__HOME__` replaced by `$HOME`, then
  `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.colorye.jump-desktop.plist`.
