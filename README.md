# Namaaz Tracker

A simple, private prayer journal for Apple Silicon Macs, written in native SwiftUI.

Track your own daily prayer record at your own pace. Nothing is automatically marked as missed.

## Features

- Five daily prayer entries: Fajr, Zuhr, Asr, Maghrib and Isha.
- Four personal statuses: not logged, prayed, missed and excused.
- Calendar and date navigation, with a seven-day overview and separate totals for prayed, missed and excused.
- No account or server required. No advertising, app-level analytics or network requests.

This is a manual journal, not a prayer-time calculator, reminder service, religious ruling, or measurement of faith. The time-of-day labels are descriptive, not scheduled prayer times.

## Build locally

Requirements: Apple Silicon Mac, macOS 14 or later, and Apple's Xcode Command Line Tools or Xcode including the macOS SDK. No package installation, paid account or third-party dependencies are needed.

From the extracted repository:

```sh
chmod +x build.sh test.sh
./test.sh
./build.sh
open "Build/Namaaz Tracker.app"
```

The build script writes only the local build output (toolchain caches may be managed by Xcode), runs the model tests, and ad-hoc signs the app. It does not install or launch it. This build has no Developer ID signature or notarization. Do not bypass macOS security warnings.

## Privacy

Prayer logs are stored as JSON data in the app's local UserDefaults domain. The app doesn't call a cloud service or request location, notification, camera or microphone access. App data is not separately encrypted; protect the Mac and any backups with appropriate device security. See [PRIVACY.md](PRIVACY.md). Do not share your journal entries in public issues.

## Project status

Version 1.0 is an Apple Silicon beta. The existing local build and synthetic model tests passed on an Apple Silicon Mac. Reproducible test scripts are provided. This source-only beta was freshly rebuilt and model-tested on an Apple Silicon Mac; its interactive UI has not been fully verified in both appearance settings. The UI uses a light palette. Intel Macs, mobile devices and cloud synchronization are not supported.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Bug reports should contain only synthetic examples or redacted information.

## License

[MIT](LICENSE). Source-only beta, no installer or binary distributed.


Developed with AI assistance under the direction of Sharik Zafar. Feedback and reproducible issues are welcome.
