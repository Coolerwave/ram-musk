#if os(macOS)
import AppKit
import RamMuskCore
import SwiftUI

/// `scripts/bundle.sh` also sets `LSUIElement`, so a bundled app never shows a Dock icon.
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.accessory)
    }
}

@main
struct RamMuskApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var monitor = MemoryMonitor()

    init() {
        // No Info.plist in a SwiftPM executable, so hide the Dock icon here.
        NSApplication.shared.setActivationPolicy(.accessory)
    }

    var body: some Scene {
        MenuBarExtra {
            DonationsMenu(monitor: monitor)
        } label: {
            Text(monitor.menuBarLabel)
                .monospacedDigit()
        }
        .menuBarExtraStyle(.window)
    }
}

final class MemoryMonitor: ObservableObject {
    @Published private(set) var snapshot: MemorySnapshot?
    @Published private(set) var quip = "Checking how much RAM is sitting this one out."

    private var tick = 0
    private var timer: Timer?

    var menuBarLabel: String {
        guard let snapshot else { return "🚀 …" }
        return ReportText.menuBarLabel(unusedBytes: snapshot.unusedBytes)
    }

    init() {
        refresh()
        // .common so the sample keeps moving while the menu panel is open.
        let timer = Timer(timeInterval: 5, repeats: true) { [weak self] _ in
            self?.refresh()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func refresh() {
        guard let snapshot = MemoryReader.read() else {
            if self.snapshot == nil {
                quip = "Memory stats are unavailable right now."
            }
            return
        }
        self.snapshot = snapshot
        quip = Quips.line(for: snapshot, tick: tick)
        tick += 1
    }

    /// Opens an X compose window. The user posts it; this app does not.
    func reportToElon() {
        guard let snapshot, let url = ReportLink.url(for: snapshot) else { return }
        NSWorkspace.shared.open(url)
    }
}

struct DonationsMenu: View {
    @ObservedObject var monitor: MemoryMonitor

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ram-musk")
                .font(.headline)

            statRow("Total", bytes: monitor.snapshot?.totalBytes)
            statRow("Used", bytes: monitor.snapshot?.usedBytes)
            statRow("Unused", bytes: monitor.snapshot?.unusedBytes, percent: unusedPercent)

            Text(monitor.quip)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("Opens a draft on X. Nothing is posted for you.")
                .font(.caption)
                .foregroundStyle(.tertiary)

            Divider()

            Button {
                monitor.reportToElon()
            } label: {
                Text("Report to Elon")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(monitor.snapshot == nil)

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(12)
        .frame(width: 280)
        .fixedSize()
    }

    private var unusedPercent: String? {
        guard let snapshot = monitor.snapshot else { return nil }
        return ReportText.formatPercent(part: snapshot.unusedBytes, of: snapshot.totalBytes)
    }

    private func statRow(_ title: String, bytes: UInt64?, percent: String? = nil) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .foregroundStyle(.secondary)
                .frame(width: 64, alignment: .leading)
            Text(bytes.map(ReportText.formatGigabytes) ?? "—")
                .monospacedDigit()
            if let percent {
                Text(percent)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Spacer(minLength: 0)
        }
    }
}
#else
@main
enum RamMuskUnsupported {
    static func main() {
        fatalError("ram-musk is a macOS 14 menu bar app.")
    }
}
#endif
