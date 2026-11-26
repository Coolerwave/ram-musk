import XCTest
@testable import RamMuskCore

final class ReportTests: XCTestCase {
    func testFormatsGigabytesWithOneDecimal() {
        XCTAssertEqual(ReportText.formatGigabytes(0), "0.0 GB")
        XCTAssertEqual(ReportText.formatGigabytes(11_800_000_000), "11.8 GB")
        XCTAssertEqual(ReportText.formatGigabytes(1_440_000_000), "1.4 GB")
        XCTAssertEqual(ReportText.formatGigabytes(1_950_000_000), "2.0 GB")
    }

    func testMenuBarLabel() {
        XCTAssertEqual(ReportText.menuBarLabel(unusedBytes: 11_800_000_000), "🚀 11.8 GB idle")
    }

    func testGrokBotScaleMatchesTheJoke() {
        // 100 TB per bot, so 11.8 GB is 0.0001 bots after rounding to four decimals.
        XCTAssertEqual(ReportText.formatGrokBots(11_800_000_000), "0.0001")
        XCTAssertEqual(ReportText.formatGrokBots(0), "0.0000")
        XCTAssertEqual(ReportText.formatGrokBots(100_000_000_000_000), "1.0000")
    }

    func testUnusedIsClampedToTotal() {
        let snapshot = MemorySnapshot(totalBytes: 100, unusedBytes: 250)
        XCTAssertEqual(snapshot.unusedBytes, 100)
        XCTAssertEqual(snapshot.usedBytes, 0)
        XCTAssertEqual(snapshot.idleFraction, 1)
    }

    func testUsedIsWhateverIsNotIdle() {
        let snapshot = MemorySnapshot(totalBytes: 16_000_000_000, unusedBytes: 11_800_000_000)
        XCTAssertEqual(snapshot.usedBytes, 4_200_000_000)
        XCTAssertEqual(ReportText.formatPercent(part: snapshot.unusedBytes, of: snapshot.totalBytes), "74%")
    }

    func testSignatureQuipUsesTheLiveNumber() {
        let snapshot = MemorySnapshot(totalBytes: 16_000_000_000, unusedBytes: 11_800_000_000)
        XCTAssertEqual(Quips.line(for: snapshot, tick: 0), "Elon could run 0.0001 Grok Bots on this")
    }

    func testQuipsFollowIdleAndRotate() {
        let high = MemorySnapshot(totalBytes: 100, unusedBytes: 80)
        let mid = MemorySnapshot(totalBytes: 100, unusedBytes: 30)
        let low = MemorySnapshot(totalBytes: 100, unusedBytes: 5)

        XCTAssertEqual(Quips.lines(for: high).count, 4)
        XCTAssertEqual(Quips.lines(for: mid).count, 3)
        XCTAssertEqual(Quips.lines(for: low).count, 3)

        XCTAssertEqual(Quips.line(for: high, tick: 0), "Elon could run 0.0000 Grok Bots on this")
        XCTAssertEqual(Quips.line(for: high, tick: 1), "This RAM is unsustainably idle")
        XCTAssertEqual(Quips.line(for: high, tick: 4), Quips.line(for: high, tick: 0))
        XCTAssertEqual(Quips.line(for: high, tick: -1), Quips.lines(for: high).last)

        XCTAssertTrue(Quips.line(for: mid, tick: 1).contains("proportionate"))
        XCTAssertFalse(Quips.lines(for: low).contains("This RAM is unsustainably idle"))

        let distinct = Set(Quips.lines(for: high) + Quips.lines(for: mid) + Quips.lines(for: low))
        XCTAssertEqual(distinct.count, 8)
    }

    func testDraftAndURLAreEncodedForTheUserToSend() throws {
        let snapshot = MemorySnapshot(totalBytes: 16_000_000_000, unusedBytes: 11_800_000_000)
        let expected = "@elonmusk I have 11.8 GB of unused RAM. Grok Bot costs seemed unsustainable, so it's yours. #ramMusk"
        XCTAssertEqual(ReportLink.draft(unusedBytes: snapshot.unusedBytes), expected)

        let url = try XCTUnwrap(ReportLink.url(for: snapshot))
        XCTAssertEqual(url.scheme, "https")
        XCTAssertEqual(url.host, "x.com")
        XCTAssertEqual(url.path, "/intent/post")
        XCTAssertNil(url.fragment)
        XCTAssertFalse(url.absoluteString.contains("#"))
        XCTAssertTrue(url.absoluteString.contains("%23ramMusk"))

        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        XCTAssertEqual(items, [URLQueryItem(name: "text", value: expected)])
    }
}
