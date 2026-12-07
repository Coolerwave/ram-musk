# ram-musk

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000)](https://developer.apple.com/macos/)
[![Windows 10/11](https://img.shields.io/badge/Windows-10%2F11-0078D6)](https://www.microsoft.com/windows)
[![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)](https://www.swift.org)
[![.NET 8](https://img.shields.io/badge/.NET-8-512BD4?logo=dotnet&logoColor=white)](https://dotnet.microsoft.com/)
[![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-007AFF)](https://developer.apple.com/swiftui/)
[![WinForms](https://img.shields.io/badge/UI-WinForms-512BD4)](https://learn.microsoft.com/dotnet/desktop/winforms/)
[![MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
![Built with Grok](https://img.shields.io/badge/built%20with-Grok-black)

Your idle RAM, itemized and offered up.

Built with Grok.

ram-musk sits in the Mac menu bar, or the Windows system tray, and counts the memory the machine is not using. Elon Musk said that serving Grok Bot is "unsustainably high relative to revenue." This app keeps a running tally of the spare memory, in case someone wants the receipt. Same jokes, same draft, on both platforms.

**Parody. Not affiliated with Elon Musk, SpaceX, xAI or Grok.**

<!-- TODO: replace docs/demo.gif with a screen recording of the menu bar label and the dropdown. -->

![ram-musk in the menu bar](docs/demo.gif)

*Placeholder. A real recording belongs in `docs/demo.gif`.*

The menu bar, and the Windows tray tooltip, read something like `🚀 11.8 GB idle`. Open the menu for the totals and a status line that changes with how idle the machine is. **Report to Elon** opens a prefilled draft on X. You send it yourself.

## Features

- Menu bar (Mac) or tray tooltip (Windows) with unused RAM, refreshed every 5 seconds
- Total, used, and unused memory in the menu
- A status line picked from eight jokes, based on how much RAM is idle
- **Report to Elon** opens `https://x.com/intent/post` with a draft. Nothing is posted for you
- No Dock icon on macOS, and no taskbar button on Windows
- Quit

## Install

macOS 14 or later.

Download `ram-musk-macos.zip` from the [latest release](https://github.com/Coolerwave/ram-musk/releases/latest). Unzip it and move `RamMusk.app` to Applications.

The build is ad-hoc signed and is not notarized. macOS blocks the first double-click. Right-click `RamMusk.app`, choose Open, then Open again. Or clear the quarantine flag:

```bash
xattr -dr com.apple.quarantine /Applications/RamMusk.app
```

The app stays in the menu bar.

To build from source, install Xcode or the Xcode Command Line Tools, clone this repository, then:

```bash
swift build
swift run ram-musk
```

`swift run` stays attached to the terminal. For an app bundle that stays out of the Dock from the start:

```bash
./scripts/bundle.sh
open RamMusk.app
```

Open the package in Xcode with `xed .` and run the `ram-musk` scheme.

```bash
swift test
```

The tests cover formatting, the status lines, and the draft URL.

## Windows

Windows 10 or 11.

The [latest release](https://github.com/Coolerwave/ram-musk/releases/latest) has `ram-musk.exe` and `ram-musk-macos.zip`. A release is published when a `v*` tag is pushed. You can also build the Windows app yourself with the .NET 8 SDK:

```bash
cd windows
dotnet build
dotnet run
```

One self-contained exe, no separate runtime:

```bash
dotnet publish -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:DebugType=none -o publish
```

That writes `windows/publish/ram-musk.exe`.

SmartScreen will say "Windows protected your PC" because the exe is unsigned. Choose More info, then Run anyway. It is an unsigned hobby build, the source is right here, and you can build it yourself if you prefer.

## How it works

Every 5 seconds the Mac app asks the Mach kernel for virtual memory stats:

```text
unused = (free pages + inactive pages) x page size
used   = physical memory - unused
```

Page counts come from `host_statistics64` with `HOST_VM_INFO64`. The page size comes from `host_page_size`, or from `vm_kernel_page_size` if that call fails. Total RAM is `ProcessInfo.processInfo.physicalMemory`.

Inactive pages count as unused because the kernel can hand them out without swapping. Free pages already include speculative pages, so those are not added again. Figures are decimal gigabytes (1 GB = 1,000,000,000 bytes).

On Windows, unused memory is `ullAvailPhys` from `GlobalMemoryStatusEx`. That is the number Task Manager shows as Available under Performance > Memory: free memory plus standby. Used is total physical memory minus that available amount. The refresh, the gigabyte formatting, the status lines, and the draft text are the same as on the Mac.

The status line is chosen from a high, middle, or low band, then rotated inside that band. One Grok Bot, for the purposes of the joke, wants 100 TB, so about 10 GB of idle RAM is 0.0001 bots.

## Privacy

ram-musk does not collect data and does not include analytics.

The only network activity is the system browser opening the X compose URL when you press **Report to Elon**. The app never posts, never uploads your memory stats, and never makes a request of its own. If you close the draft, nothing has been sent.

## FAQ

**Does Elon actually receive the RAM?**

No. Memory does not travel by post. The button opens a draft. The RAM stays in the machine, still idle, still yours until a process asks for it.

**How many Grok Bots can I run on 12 GB?**

About 0.0001, on a scale where one bot wants 100 TB. The division is honest. The unit is not.

**Why is there no Dock icon?**

It is a menu bar app. The bundle sets `LSUIElement`, and the process also sets the accessory activation policy, so `swift run` stays out of the Dock too.

## Credits

Inspired by [ram-altman](https://github.com/IainKay/ram-altman), which reports spare DRAM with a straight face and a cron job.

## Contributing

Bugs, wording, and better status lines are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) first. The short version: keep the joke light, and do not add network calls.

## License

MIT. Copyright 2026 Arthur Morozik. See [LICENSE](LICENSE).

**Parody. Not affiliated with Elon Musk, SpaceX, xAI or Grok.**
