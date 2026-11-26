# Contributing

Thanks for looking. The app is small on purpose.

## Ground rules

- macOS 14 or later for the menu bar app (SwiftUI). Windows 10 or 11 for the tray app in `windows/` (.NET 8, WinForms).
- Keep the joke light. It is a parody of a cost comment, not a pile-on.
- Do not add network calls, analytics, or anything that posts for the user. **Report to Elon** opens a draft. That is the whole network story.
- Leave `swift build` and `swift test` green.

## Before you open a pull request

```bash
swift test
swift build
dotnet build windows/RamMusk.Windows.csproj
```

Say what changed and why. Bug reports can use the issue template.

**Parody. Not affiliated with Elon Musk, SpaceX, xAI or Grok.**
