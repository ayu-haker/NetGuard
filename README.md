# NetGuard - Android Ad Blocker

[![Platform](https://img.shields.io/badge/platform-Android-brightgreen)](https://github.com/ayushmanbosuroy/NetGuard)
[![Language](https://img.shields.io/badge/language-Flutter-blue)](https://flutter.dev)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A VPN-based ad blocker for Android that blocks ads across all apps without requiring root access.

## Features

- **No Root Required** - Uses Android VPN service to filter traffic locally
- **Blocks Ads System-Wide** - Works across all apps (browsers, games, social media)
- **YouTube Ad Blocking** - Blocks known YouTube ad domains
- **Tracking Protection** - Blocks analytics and tracking domains
- **Custom Blocklists** - Toggle EasyList, EasyPrivacy, NoCoin, and YouTube ads
- **Custom Domains** - Manually add domains to block
- **Live Statistics** - See blocked vs allowed requests in real-time
- **Battery Efficient** - Lightweight VPN with minimal battery impact
- **Material Design 3** - Modern UI with light/dark theme support
- **Boot Persistence** - Auto-starts after device reboot

## Screenshots

| Protection | Settings | Statistics |
|------------|----------|------------|
| *Coming Soon* | *Coming Soon* | *Coming Soon* |

## How It Works

NetGuard creates a local VPN on your device using Android's `VpnService` API. It intercepts all DNS queries, extracts the domain names, and matches them against a built-in blocklist of known ad-serving domains. When a match is found, the request is silently dropped.

## Download

[Download APK](apk/NetGuard-v1.0.apk)

## Tech Stack

- **Frontend:** Flutter 3.x (Dart)
- **Native:** Kotlin (VpnService)
- **Architecture:** Provider (State Management)
- **Min SDK:** Android 6.0 (API 23)
- **Target SDK:** Android 14+ (API 34+)

## Building from Source

### Prerequisites

- Flutter SDK 3.x
- Android Studio
- JDK 17+

### Steps

```bash
# Clone the repository
git clone https://github.com/ayushmanbosuroy/NetGuard.git
cd NetGuard

# Install dependencies
flutter pub get

# Build
flutter run              # Run on connected device
flutter build apk        # Build release APK
```

## Blocklist Coverage

NetGuard blocks ads from:
- Common ad networks (AdMob, DoubleClick, Taboola, Outbrain, etc.)
- Social media trackers (Facebook, Twitter, Instagram pixels)
- Analytics services (Google Analytics, Mixpanel, Amplitude)
- Cryptocurrency mining domains (Coinhive, etc.)
- YouTube ad domains
- Standard EasyList rules

## VPN vs Traditional Blockers

| Feature | NetGuard (VPN) | Hosts File (Root) | DNS (Private DNS) |
|---------|---------------|-------------------|-------------------|
| **Root Required** | ❌ | ✅ | ❌ |
| **Per-App Filtering** | ✅ | ❌ | ❌ |
| **Real-time Stats** | ✅ | ❌ | ❌ |
| **Custom Blocklists** | ✅ | ✅ | ⚠️ Limited |
| **Battery Impact** | Low | None | None |

## License

```
MIT License

Copyright (c) 2026 Ayushman Bosu Roy

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Disclaimer

NetGuard is a privacy tool. It does not collect any user data. All filtering happens locally on your device. The VPN is managed entirely on-device and no traffic is routed through external servers.
