# ClaudeUsageBar

A small macOS menu bar app that shows how much of your Claude usage limits you have used, compared with where you should be to use them fully before they reset.

> Unofficial project. It is not affiliated with or endorsed by Anthropic.

## Features

- Menu bar gauge and percentages for the 5-hour session and the 7-day window
- Progress bars in the menu (green below 60%, orange from 60%, red from 85%)
- "Plan" marker: the usage you would have by now if you spread the limit evenly until reset
  - 5-hour session: updated per minute
  - 7-day window: updated per hour
- Time left until each window resets
- Refreshes every 5 minutes, backs off when rate limited, and keeps showing the last known data

## Requirements

- macOS with the Swift compiler (`xcode-select --install`)
- [Claude Code](https://claude.com/claude-code), signed in with a Claude subscription

## Install

From the project folder:

```bash
Scripts/build.sh install
```

```bash
open ~/Applications/ClaudeUsageBar.app
```

The first time, macOS may ask to allow access to the `Claude Code-credentials` Keychain item. Choose **Always Allow**.

To build without installing, run `Scripts/build.sh`. The app is written to `build/`.

### Start at login

Add the app under **System Settings → General → Login Items**.

## Usage

The menu bar shows `5-hour% · 7-day%`. Click it to see details.

| In the menu | Meaning |
| --- | --- |
| Colored bar | Usage so far |
| Blue area and line | Planned usage by now |
| `Plan 40% · 15% left` | You can use 15% more and stay on plan |
| `Plan 40% · 10% over` | You are ahead of plan |
| **Refresh** (⌘R) | Fetch now (ignored within 15 seconds of the last request) |
| **Quit** (⌘Q) | Close the app |

A `⚠︎` in the menu bar means the latest request failed and the numbers are cached. Open the menu to see why.

## Troubleshooting

| Message | What to do |
| --- | --- |
| `Cannot read token` | Run `claude` and sign in |
| `Token expired (HTTP 401)` | Run `claude` once so it refreshes the token |
| `Rate limited (HTTP 429)` | Wait; the app retries automatically |

## Privacy and limitations

- The app reads the Claude Code access token from your Keychain and sends it only to `api.anthropic.com`. It does not store or refresh the token.
- It uses an undocumented usage endpoint (`/api/oauth/usage`), which may change or stop working at any time.

## Uninstall

Quit the app, remove it from Login Items, then:

```bash
rm -rf ~/Applications/ClaudeUsageBar.app
```

```bash
defaults delete local.claude.usagebar
```

## Project layout

```
Sources/ClaudeUsageBar/
  main.swift            entry point
  AppDelegate.swift     menu bar item, menu, refresh and caching
  UsageService.swift    Keychain token and API request
  UsagePlan.swift       planned usage calculation
  UsageRow.swift        progress bar view
  MenuBarIcon.swift     gauge icon
Resources/              Info.plist and app icon
Scripts/
  build.sh              build (and optionally install) the app
  make_icns.sh          regenerate the app icon
  make_icon.swift       icon drawing code
```
