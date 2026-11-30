# macAuthenticator

A minimal, native two-factor authentication (2FA) app for the macOS menu bar. It is written in **pure Swift in a single file**, with **zero third-party dependencies**.

![macAuthenticator running in the macOS menu bar](sample.webp)

[![Latest release](https://img.shields.io/github/v/release/wassupandre/MacAuthenticator)](https://github.com/wassupandre/MacAuthenticator/releases/latest)
![Platform](https://img.shields.io/badge/platform-macOS%2011%2B-lightgrey)
![Swift](https://img.shields.io/badge/swift-5-orange)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

---

## Table of Contents

- [About](#about)
- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [Updating](#updating)
- [Security](#security)
- [Building from Source](#building-from-source)
- [Releasing a New Version](#releasing-a-new-version)
- [Project Structure](#project-structure)
- [Code Walkthrough](#code-walkthrough)
- [Contributing](#contributing)
- [Roadmap and Ideas](#roadmap-and-ideas)
- [Troubleshooting](#troubleshooting)
- [License](#license)

---

## About

**macAuthenticator** started as a hands-on project among coworkers to encourage programming practice. It explores what you can build on macOS using only Apple's native frameworks (`AppKit`, `CryptoKit`, `CoreImage`, `Security`, `ServiceManagement` and `Carbon`), with no third-party libraries, package managers or background servers.

All of the app's source code lives in one file, `MacAuthenticator.swift`, which is easy to read, audit and compile straight from the terminal.

---

## Features

### 2FA protocols

- **TOTP** and **HOTP** (RFC 6238 / RFC 4226) with `SHA-1`, `SHA-256` and `SHA-512`.
- Secrets in **Base32** or **hexadecimal**.
- **Steam Guard**: 5-character alphanumeric codes with Steam's custom alphabet.
- **Battle.net**: 8-digit numeric codes.

### QR code import

- Reads QR codes from images on disk (PNG, JPG, screenshots and so on) using `CoreImage` (`CIDetector`).
- Supports standard `otpauth://` URIs and **Google Authenticator bulk exports** (`otpauth-migration://`), using a Protobuf parser written from scratch.
- You can select **several images at once**. Google Authenticator splits exports with more than 10 accounts across multiple QR codes ("1 of N"), and macAuthenticator warns you if any of them are missing.
- Accounts that are already in the app are skipped, so importing the same QR code twice never creates duplicates.

### Account management

- **Drag and drop** to reorder accounts. The order is saved.
- **Removed list**: the `−` button next to an account hides it from the main list without deleting its secret. You can open **Removed** from the right-click menu to restore an account or delete it permanently.
- The popover **scrolls** when you have more accounts than fit on screen.

### Menu bar experience

- A custom vector icon (an Apple-style padlock) drawn as a *template image*, so it adapts to Light and Dark Mode.
- **Left-click** opens the popover with your codes. A code turns red during its last 5 seconds before it renews.
- **Click a code** to copy it to the clipboard. The app shows a "Copied!" confirmation.
- **Right-click** (or `Control`-click) opens the menu: **Import QR code…**, **Removed**, **Configure shortcut…**, **Launch at login**, **Check for updates…** and **Quit macAuthenticator** (`⌘Q`).

### System integration

- **Global keyboard shortcut**: set any key combination (for example `⌥⌘A`) to open or close the popover from any app. No Accessibility permission is needed.
- **Launch at login**: integrates with macOS Login Items and shows a `✓` in the menu when it is on.
- **Automatic language**: the interface follows your macOS language. It is available in **English**, **Portuguese**, **Spanish**, **French**, **German**, **Italian**, **Japanese** and **Simplified Chinese**.
- **Built-in updater**: checks GitHub Releases, then downloads, installs and relaunches the new version for you.

---

## Installation

1. Download `MacAuthenticator.zip` from the [latest release](https://github.com/wassupandre/MacAuthenticator/releases/latest).
2. Unzip it and move **MacAuthenticator.app** to your **Applications** folder.
3. Open the app. The padlock icon appears in the menu bar. There is no Dock icon and no window.

> **First launch:** the app is signed ad hoc, not notarized by Apple, so macOS may say it "cannot be verified". To allow it, open **System Settings → Privacy & Security**, scroll down and click **Open Anyway**. You can also run this command once:
>
> ```bash
> xattr -dr com.apple.quarantine /Applications/MacAuthenticator.app
> ```

**Requirements:** macOS 11 Big Sur or later. The app runs natively on both Apple Silicon and Intel (universal binary).

---

## Usage

1. **Add accounts.** Right-click the menu bar icon, choose **Import QR code…** and select one or more images that contain 2FA QR codes.
   - **From a website:** when a service shows you a 2FA QR code, take a screenshot (`⇧⌘4`) and import it.
   - **From Google Authenticator:** on your phone, go to **Transfer accounts → Export accounts**. If it shows "1 of N", tap **Next** and take a screenshot of each QR code. Then import all of the images in one go.
2. **Get a code.** Left-click the icon, or press your global shortcut, and click a code to copy it.
3. **Organize.** Drag accounts to reorder them, or click `−` to move an account to **Removed**.
4. **Set a shortcut.** Right-click and choose **Configure shortcut…**, then press the key combination you want.
5. **Start with your Mac.** Right-click and choose **Launch at login**. This opens the macOS Login Items settings.

### Trying other languages

You can run the app in any supported language without changing your Mac's language:

```bash
./MacAuthenticator.app/Contents/MacOS/MacAuthenticator -AppleLanguages "(en)"   # English
./MacAuthenticator.app/Contents/MacOS/MacAuthenticator -AppleLanguages "(es)"   # Spanish
./MacAuthenticator.app/Contents/MacOS/MacAuthenticator -AppleLanguages "(ja)"   # Japanese
```

---

## Updating

Right-click the menu bar icon and choose **Check for updates…**.

- If a newer version has been published, macAuthenticator downloads `MacAuthenticator.zip` from the latest GitHub release and checks that the package is valid and properly signed. It then replaces the app and relaunches it. You don't need to do anything.
- If you already have the latest version, the app tells you so.

The app must be in a folder you can write to, such as **Applications**, for the update to replace it. After an update, macOS may ask once for your password so the new version can read the Keychain. Choose **Always Allow**.

---

## Security

- **Offline by default.** The only network request happens when you click **Check for updates…**. It calls GitHub's public Releases API and downloads the release `.zip`. Secrets, codes and personal data never leave your Mac.
- **macOS Keychain storage.** All secrets, active and removed, are encrypted and managed by the system through `Security.framework` (`SecItemAdd` / `SecItemUpdate`). They use `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`, so they are only readable while the Mac is unlocked and are never synced or exported.
- **Clipboard protection.** Copied codes are marked with `org.nspasteboard.TransientType` and `org.nspasteboard.ConcealedType`, so clipboard managers such as Raycast, Alfred or Maccy don't save them. The clipboard is also cleared automatically after **30 seconds**.
- **Screen capture protection.** The popover window uses `sharingType = .none`, so your codes don't appear in screen shares, recordings or screenshots.

---

## Building from Source

You only need a Mac with the Xcode **Command Line Tools** installed:

```bash
xcode-select --install
```

### Build the app bundle (recommended)

```bash
git clone https://github.com/wassupandre/MacAuthenticator.git
cd MacAuthenticator
./build.sh
open MacAuthenticator.app
```

`build.sh` does the following:

1. Compiles for Apple Silicon (`arm64`) and Intel (`x86_64`) and merges the two into a universal binary with `lipo`.
2. Generates the app icon (`AppIcon.icns`) from `make_icon.swift` using `sips` and `iconutil`.
3. Writes `Info.plist`, using the version from `AppInfo.version` in `MacAuthenticator.swift`.
4. Signs the bundle ad hoc with `codesign`.
5. Packages `MacAuthenticator.zip` with `ditto`.

### Quick run from the terminal

For fast iteration while developing:

```bash
swiftc MacAuthenticator.swift -o macauth && ./macauth
```

Some features only work in the `.app` bundle, such as **Launch at login** and **Check for updates…**.

---

## Releasing a New Version

Releases are automated with `deploy.sh`. It requires the [GitHub CLI](https://cli.github.com/):

```bash
brew install gh
gh auth login
```

Then run `deploy.sh` from the `main` branch:

```bash
./deploy.sh                       # patch: 1.0.0 -> 1.0.1
./deploy.sh minor                 # minor: 1.0.0 -> 1.1.0
./deploy.sh major                 # major: 1.0.0 -> 2.0.0
./deploy.sh 1.4.2 "Release notes" # explicit version with custom notes
```

The script:

1. Calculates the new version and asks you to confirm.
2. Updates `AppInfo.version` in `MacAuthenticator.swift`.
3. Runs `build.sh`.
4. Commits, creates the `vX.Y.Z` tag and pushes both to GitHub.
5. Publishes a GitHub release with `MacAuthenticator.zip` attached. Notes are generated automatically unless you pass your own.

As soon as the release is published, existing users get the new version from **Check for updates…**.

---

## Project Structure

| File | Purpose |
| :--- | :--- |
| `MacAuthenticator.swift` | The entire app: UI, OTP logic, QR import, Keychain storage and updater. |
| `make_icon.swift` | Draws the 1024 × 1024 app icon used by `build.sh`. |
| `build.sh` | Compiles the universal binary and builds the `.app` bundle, icon and `.zip`. |
| `deploy.sh` | Bumps the version, builds, tags and publishes a GitHub release. |
| `MacAuthenticator.app` / `MacAuthenticator.zip` | Build output. |
| `sample.webp` | Screenshot used in this README. |
| `LICENSE` | MIT License. |

---

## Code Walkthrough

`MacAuthenticator.swift` is split into sections marked with `// MARK:` comments, which makes it easier to study as a group:

| Section | What it does | Concepts involved |
| :--- | :--- | :--- |
| `Versão do App` | Holds the app version, the GitHub repository and the release asset name. | Static constants. |
| `Localização (Multi-idiomas)` | Detects the macOS language and translates the whole interface. | `Locale.preferredLanguages`, dictionaries keyed by an `enum`. |
| `Atalho Global (Carbon HotKey)` | Registers system-wide hotkeys and captures key combinations in the UI. | `Carbon` (`RegisterEventHotKey`, `UCKeyTranslate`), `UserDefaults`. |
| `Modelo` | Defines `OTPEntry`, `VaultData`, `OTPType` and `OTPAlgorithm`. | `Codable`, enums with raw values. |
| `Lógica OTP` | Implements Base32, hex, HMAC and dynamic truncation. | Bitwise operations, big-endian encoding, `CryptoKit`. |
| `Importação de QR code` | Reads images and parses `otpauth://` URIs and Google Authenticator payloads. | `CoreImage` (`CIDetector`), `URLComponents`, binary Protobuf decoding (varints). |
| `Armazenamento Seguro (macOS Keychain)` | Saves, updates and migrates active and removed accounts. | `Security.framework` (`SecItem*`). |
| `Atualização Automática (GitHub Releases)` | Checks for, downloads, verifies and installs new versions. | `URLSession`, `JSONSerialization`, `Process`, `codesign`, `ditto`. |
| `Interface` | Builds the menu bar icon, popover, drag and drop and context menu. | `AppKit` (`NSBezierPath`, `NSStatusItem`, `NSPopover`, `NSScrollView`), `SMAppService`. |

---

## Contributing

Contributions are welcome, whether they are bug fixes, new features, translations or documentation.

### Ground rules

- **Keep it pure Swift in a single file.** All app code belongs in `MacAuthenticator.swift`. Please don't add third-party dependencies, Swift packages or an Xcode project. Being simple to read and compile is the point of the project.
- **Keep the menu bar clean.** Secondary and administrative actions go in the right-click menu.
- **Translate every new string.** Add a case to `L10n.Key` and an entry for **all 8 languages** in `L10n.translations`. If you can't translate one, add the English text and mention it in your pull request.
- **Never weaken security.** Secrets must stay in the Keychain, and the app should only use the network for the update check.

### Workflow

1. **Fork** the repository and create a branch from `main`:
   ```bash
   git checkout -b feature/my-feature
   ```
2. Make your changes and build with `./build.sh`. Make sure it compiles with no errors or warnings.
3. Test what you changed by hand in the `.app`: import, copy, reorder, remove and restore, shortcut, and any other affected flows.
4. Commit with a clear message that describes **what** changed and **why**.
5. Open a **pull request** against `main` with a short description, and add screenshots if the UI changed.

Only maintainers publish releases with `deploy.sh`, so please don't change `AppInfo.version` in your pull request.

### Reporting bugs and suggesting features

Open an [issue](https://github.com/wassupandre/MacAuthenticator/issues). For a bug, include your macOS version, the app version and steps to reproduce it. **Never include real 2FA secrets or QR codes** in issues or screenshots.

---

## Roadmap and Ideas

Want to practice by contributing? Here are some ideas:

- [ ] Capture QR codes directly from the screen without saving an image first (`ScreenCaptureKit`).
- [ ] Show a circular progress indicator with the time left on each code.
- [ ] Add a quick search field for people with many accounts.
- [ ] Add manual account entry (type in a secret without a QR code).
- [ ] Export accounts to an encrypted backup.
- [ ] Generate a `.dmg` installer.

---

## Troubleshooting

**Only some of my Google Authenticator accounts were imported.**
Google Authenticator splits exports into QR codes of up to 10 accounts each. Tap **Next** on your phone to see the rest, take a screenshot of each one and import them together. macAuthenticator tells you how many are missing.

**macOS says the app "cannot be verified" or is damaged.**
See the first-launch note under [Installation](#installation).

**"Check for updates…" says it couldn't update.**
Move `MacAuthenticator.app` to a folder you can write to, such as **Applications**, and try again. Check your internet connection too.

**The Finder still shows the old icon after an update.**
This is the Finder's icon cache. Move the app to another folder and back, or run `killall Finder`.

---

## License

macAuthenticator is released under the [MIT License](LICENSE). You are free to use, modify and distribute it, as long as the copyright notice is kept.

By contributing, you agree that your contributions are licensed under the same terms.
