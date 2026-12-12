import XCTest
#if canImport(FryDay)
@testable import FryDay
#else
@testable import ExposureCore
#endif

final class ForecastRefreshTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_789_812_000)
    private func snapshot() -> WeatherSnapshot {
        WeatherSnapshot(latitude: 37.7, longitude: -122.4, updatedAt: start,
            samples: [UVSample(date: start, uv: 8), UVSample(date: start.addingTimeInterval(3600), uv: 4), UVSample(date: start.addingTimeInterval(7200), uv: 0)],
            maxUV: 8, sunrise: nil, sunset: nil)
    }
    func testWidgetUVAdvancesWithoutNetworkFetch() throws {
        let value = snapshot()
        XCTAssertEqual(try XCTUnwrap(ForecastRefreshPolicy.uv(at: start.addingTimeInterval(900), snapshot: value)), 7, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(ForecastRefreshPolicy.uv(at: start.addingTimeInterval(1800), snapshot: value)), 6, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(ForecastRefreshPolicy.uv(at: start.addingTimeInterval(5400), snapshot: value)), 2, accuracy: 0.001)
    }
    func testFreshForecastDoesNotRequestNetworkRefresh() {
        XCTAssertFalse(ForecastRefreshPolicy.shouldRefresh(now: start.addingTimeInterval(3600), updatedAt: start, lastAttempt: nil))
        XCTAssertTrue(ForecastRefreshPolicy.shouldRefresh(now: start.addingTimeInterval(10800), updatedAt: start, lastAttempt: nil))
    }
    func testFailureRetryIsThrottled() {
        let now = start.addingTimeInterval(15000)
        XCTAssertFalse(ForecastRefreshPolicy.shouldRefresh(now: now, updatedAt: start, lastAttempt: now.addingTimeInterval(-60)))
        XCTAssertTrue(ForecastRefreshPolicy.shouldRefresh(now: now, updatedAt: start, lastAttempt: now.addingTimeInterval(-10800)))
    }
    func testOutOfCoverageNeverDisplaysFrozenUV() {
        XCTAssertNil(ForecastRefreshPolicy.uv(at: start.addingTimeInterval(8000), snapshot: snapshot()))
    }
    func testOldForecastExpiresEvenWithCoverage() {
        var value = snapshot()
        value.updatedAt = start.addingTimeInterval(-90000)
        XCTAssertNil(ForecastRefreshPolicy.uv(at: start.addingTimeInterval(900), snapshot: value))
    }
    func testTimelineHasQuarterHourEntriesAndExpiryCoverage() {
        let dates = ForecastRefreshPolicy.timelineDates(from: start)
        XCTAssertEqual(dates.count, 97)
        XCTAssertEqual(dates[1].timeIntervalSince(dates[0]), 900)
        XCTAssertEqual(dates.last?.timeIntervalSince(start), 86400)
    }
    func testWidgetRefreshRecoversFromBackwardClockJump() {
        let future = start.addingTimeInterval(7200)
        XCTAssertTrue(ForecastRefreshPolicy.shouldRefresh(now: start, updatedAt: future, lastAttempt: future))
    }
    func testWeatherClientDecodeInterpolatesCloudsAndPreservesGaps() throws {
        let t0 = start.timeIntervalSince1970
        let json = """
        {
          "hourly": {
            "time": [\(t0), \(t0 + 3600), \(t0 + 7200), \(t0 + 10800)],
            "uv_index": [-1.0, 6.0, null, 8.0],
            "cloud_cover": [20.0, 60.0, 80.0, 120.0]
          },
          "daily": {
            "uv_index_max": [8.5, 7.0],
            "sunrise": [\(t0 - 7200), \(t0 + 79200)],
            "sunset": [\(t0 + 28800), \(t0 + 115200)]
          }
        }
        """
        let snapshot = try WeatherClient.decode(data: Data(json.utf8), latitude: 37.7, longitude: -122.4, altitude: 150, now: start.addingTimeInterval(1800))
        XCTAssertEqual(snapshot.samples.count, 3)
        XCTAssertEqual(UVSample.value(at: start, in: snapshot.samples), 0)
        XCTAssertEqual(try XCTUnwrap(UVSample.value(at: start.addingTimeInterval(1800), in: snapshot.samples)), 3, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(UVSample.value(at: start.addingTimeInterval(3600), in: snapshot.samples)), 6, accuracy: 0.001)
        XCTAssertNil(UVSample.value(at: start.addingTimeInterval(5400), in: snapshot.samples))
        XCTAssertEqual(try XCTUnwrap(snapshot.cloudCover(at: start.addingTimeInterval(1800))), 40, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(snapshot.cloudCover(at: start.addingTimeInterval(10800))), 100, accuracy: 0.001)
        XCTAssertNil(snapshot.cloudCover(at: start.addingTimeInterval(25 * 3600)))
    }
    func testMoonPhaseReturnsValidSymbolsAcrossCycle() {
        for day in 0..<30 {
            let icon = MoonPhase.iconName(at: start.addingTimeInterval(Double(day) * 86400))
            XCTAssertTrue(icon.hasPrefix("moonphase."))
        }
    }
}
