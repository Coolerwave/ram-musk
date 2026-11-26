# ram-musk

A menu bar app that watches the RAM your Mac isn't using and offers to donate it to Elon.

**Parody. Not affiliated with Elon Musk, SpaceX, xAI or Grok.**

![ram-musk in the menu bar](docs/demo.gif)

Elon Musk said that serving Grok Bot is "unsustainably high relative to revenue." ram-musk looks, every five seconds, at how much memory is free or inactive, and keeps the spare amount on offer.

The menu bar reads something like `🚀 11.8 GB idle`. Open it for total, used, and unused RAM, plus a status line that changes with how idle the machine is. **Report to Elon** opens a prefilled draft on X. You send it yourself. The app never posts, and the only network activity is that browser window.

Inspired by [ram-altman](https://github.com/IainKay/ram-altman).

## Build and run

macOS 14 or later, with Xcode or the Xcode Command Line Tools.

```bash
swift build
swift run ram-musk
```

`swift run` stays attached to the terminal. To get an app bundle that stays out of the Dock from the start:

```bash
./scripts/bundle.sh
open ram-musk.app
```

Open the package in Xcode with `xed .` and run the `ram-musk` scheme.

```bash
swift test
```

The tests cover formatting, the status lines, and the draft URL. They do not need a Mac.

## What counts as unused

```text
unused = (free pages + inactive pages) × page size
used   = physical memory − unused
```

Page counts come from `host_statistics64` (`HOST_VM_INFO64`). The page size comes from `host_page_size`, or `vm_kernel_page_size` if that call fails. Physical memory is `ProcessInfo.processInfo.physicalMemory`. Inactive memory counts as unused because the kernel can hand those pages out without swapping. Free pages already include speculative pages, so those are not added again. Figures are shown in decimal gigabytes.

## License

MIT. Copyright 2026 Arthur Morozik. See [LICENSE](LICENSE).
