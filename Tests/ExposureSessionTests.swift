import XCTest
#if canImport(FryDay)
@testable import FryDay
#else
@testable import ExposureCore
#endif

final class ExposureSessionTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_789_812_000)
    private func forecast(_ uv: Double = 5) -> [UVSample] {
        (0...4).map { UVSample(date: start.addingTimeInterval(Double($0) * 3600), uv: uv) }
    }
    private func session(settings: ExposureSettings = ExposureSettings()) -> ExposureSession {
        ExposureSession(start: start, reminderDate: start.addingTimeInterval(1200), segments: [ExposureSegment(start: start, settings: settings, forecast: forecast())])
    }

    func testWarningIntegratesConstantUV() {
        let value = session()
        let date = value.exposureWarningDate(now: start)!
        XCTAssertEqual(date.timeIntervalSince(start), 425 * 60 / 5, accuracy: 1)
    }

    func testCurrentRateBurnEstimateDoesNotIncludeOvernightForecast() throws {
        let settings = ExposureSettings(skin: .type2)
        let uv = 250.0 / 58
        let value = ExposureSession(start: start, reminderDate: start, segments: [
            ExposureSegment(start: start, settings: settings, forecast: [
                UVSample(date: start, uv: uv),
                UVSample(date: start.addingTimeInterval(1800), uv: 0),
                UVSample(date: start.addingTimeInterval(3600), uv: 0)
            ] + (2...15).map { UVSample(date: start.addingTimeInterval(Double($0) * 3600), uv: 0) } + [
                UVSample(date: start.addingTimeInterval(16 * 3600), uv: 5),
                UVSample(date: start.addingTimeInterval(17 * 3600), uv: 5)
            ])
        ])
        let warning = try XCTUnwrap(value.exposureWarningDate(now: start))
        XCTAssertGreaterThan(warning.timeIntervalSince(start), 15 * 3600)
        XCTAssertEqual(try XCTUnwrap(settings.estimatedBurnDuration(uv: uv)), 58 * 60, accuracy: 0.001)
    }

    func testCurrentRateBurnEstimateInputs() throws {
        for (skin, minutes) in zip(SkinType.allCases, [150.0, 250, 425, 600, 850, 1100]) {
            let settings = ExposureSettings(skin: skin)
            XCTAssertEqual(try XCTUnwrap(settings.estimatedBurnDuration(uv: 5)), minutes * 60 / 5, accuracy: 0.001)
        }
        var settings = ExposureSettings()
        for uv in [0.0, -1, .nan, .infinity] {
            XCTAssertNil(settings.estimatedBurnDuration(uv: uv))
        }
        let duration = settings.estimatedBurnDuration(uv: 5)
        settings.sunscreen = .spf100
        settings.clothing = .heavy
        XCTAssertEqual(settings.estimatedBurnDuration(uv: 5), duration)
    }
    func testWarningMovesEarlierWithRisingUVWithoutResettingDose() {
        var value = session()
        let change = start.addingTimeInterval(1800)
        value.segments.append(ExposureSegment(start: change, settings: ExposureSettings(), forecast: forecast(10)))
        let date = value.exposureWarningDate(now: change)!
        XCTAssertEqual(date.timeIntervalSince(start), 3450, accuracy: 1)
    }
    func testWarningMovesLaterWithFallingUV() {
        var value = session()
        let change = start.addingTimeInterval(1800)
        value.segments.append(ExposureSegment(start: change, settings: ExposureSettings(), forecast: forecast(2)))
        XCTAssertEqual(value.exposureWarningDate(now: change)!.timeIntervalSince(start), 10050, accuracy: 1)
    }
    func testWarningDoesNotExtrapolateOrWarnAfterEnd() {
        var value = session()
        value.segments[0].forecast = [UVSample(date: start, uv: 5), UVSample(date: start.addingTimeInterval(60), uv: 5)]
        XCTAssertNil(value.exposureWarningDate(now: start))
        value.end = start.addingTimeInterval(30)
        XCTAssertNil(value.exposureWarningDate(now: start))
    }
    func testAlreadyExceededWarningIsImmediate() {
        XCTAssertEqual(session().exposureWarningDate(now: start.addingTimeInterval(6000)), start.addingTimeInterval(6000))
    }

    func testBackgroundIntervalCountsElapsedTimeForBothEstimates() {
        let value = session(), end = start.addingTimeInterval(1800)
        let totals = value.totals(until: end)
        XCTAssertEqual(totals.iu, ExposureSettings().hourlyIU(uv: 5) / 2, accuracy: 0.001)
        XCTAssertEqual(totals.med, ExposureSettings().medPerSecond(uv: 5) * 1800, accuracy: 0.000001)
        XCTAssertEqual(totals.coveredSeconds, 1800)
    }
    func testBackgroundAndForegroundGiveSameResult() {
        let value = session(), end = start.addingTimeInterval(1800)
        let expected = value.totals(until: end)
        var iu = 0.0, med = 0.0
        for i in 0..<30 {
            let a = start.addingTimeInterval(Double(i) * 60), b = a.addingTimeInterval(60)
            let part = value.totals(until: b, since: a)
            iu += part.iu; med += part.med
        }
        XCTAssertEqual(iu, expected.iu, accuracy: 0.000001)
        XCTAssertEqual(med, expected.med, accuracy: 0.000001)
    }
    func testCorrectedEndTimeRecalculatesAmount() {
        let value = session()
        let hour = value.totals(until: start.addingTimeInterval(3600))
        let tenMinutes = value.totals(until: start.addingTimeInterval(600))
        XCTAssertEqual(tenMinutes.iu * 6, hour.iu, accuracy: 0.001)
    }
    func testSettingsChangeDoesNotRewriteEarlierExposure() {
        var value = session()
        var covered = ExposureSettings(); covered.clothing = .heavy
        value.segments.append(ExposureSegment(start: start.addingTimeInterval(1800), settings: covered, forecast: forecast()))
        let expected = (ExposureSettings().hourlyIU(uv: 5) + covered.hourlyIU(uv: 5)) / 2
        XCTAssertEqual(value.totals(until: start.addingTimeInterval(3600)).iu, expected, accuracy: 0.001)
    }
    func testNewForecastDoesNotRewriteElapsedExposure() {
        var value = session()
        value.segments.append(ExposureSegment(start: start.addingTimeInterval(1800), settings: ExposureSettings(), forecast: forecast(0)))
        XCTAssertEqual(value.totals(until: start.addingTimeInterval(3600)).iu, ExposureSettings().hourlyIU(uv: 5) / 2, accuracy: 0.001)
    }
    func testMissingForecastIsNotExtrapolated() {
        let totals = session().totals(until: start.addingTimeInterval(6 * 3600))
        XCTAssertEqual(totals.coveredSeconds, 4 * 3600)
        XCTAssertEqual(totals.iu, ExposureSettings().hourlyIU(uv: 5) * 4, accuracy: 0.001)
    }
    func testMissingHourlyValueIsNotInterpolatedAcrossGap() {
        let samples = [UVSample(date: start, uv: 5), UVSample(date: start.addingTimeInterval(7200), uv: 5)]
        XCTAssertNil(ExposureSession.uv(at: start.addingTimeInterval(3600), in: samples))
    }
    func testCompletedSessionNeverAccruesMoreTime() {
        var value = session(); value.end = start.addingTimeInterval(600)
        XCTAssertEqual(value.totals(until: start.addingTimeInterval(7200)), value.totals(until: start.addingTimeInterval(600)))
    }
    func testDailyTotalsSplitAtBoundary() {
        let value = session(), boundary = start.addingTimeInterval(1800), end = start.addingTimeInterval(3600)
        let first = value.totals(until: boundary), second = value.totals(until: end, since: boundary)
        XCTAssertEqual(first.iu + second.iu, value.totals(until: end).iu, accuracy: 0.001)
    }
    func testAtomicArchiveRestoresOlderUnfinishedSession() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SessionFileStore(url: folder.appendingPathComponent("sessions.json"))
        let archive = SessionArchive(active: session())
        try store.save(archive)
        let restored = try store.load()
        XCTAssertEqual(restored.active?.id, archive.active?.id)
        XCTAssertEqual(restored.active?.start, start)
    }
    func testCompletionIsIdempotentAndNotDoubleCounted() {
        var archive = SessionArchive(active: session())
        archive.complete(at: start.addingTimeInterval(600))
        archive.complete(at: start.addingTimeInterval(600))
        XCTAssertNil(archive.active)
        XCTAssertEqual(archive.completed.count, 1)
    }
    func testCorruptArchiveFailsInsteadOfReturningEmptyHistory() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("sessions.json")
        try Data("not JSON".utf8).write(to: url)
        XCTAssertThrowsError(try SessionFileStore(url: url).load())
        XCTAssertEqual(try String(contentsOf: url), "not JSON")
    }
    func testFailedWriteLeavesCallerStateUnchanged() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: file) }
        try Data().write(to: file)
        let archive = SessionArchive(active: session())
        XCTAssertThrowsError(try SessionFileStore(url: file.appendingPathComponent("sessions.json")).save(archive))
        XCTAssertNotNil(archive.active)
    }
    func testAgeFactorHasNoSeventiethBirthdayCliff() {
        var a = ExposureSettings(), b = ExposureSettings(); a.age = 69; b.age = 70
        XCTAssertLessThan(abs(a.hourlyIU(uv: 5) - b.hourlyIU(uv: 5)) / a.hourlyIU(uv: 5), 0.06)
    }
    func testInvalidUVDoesNotProduceInvalidAmounts() {
        XCTAssertEqual(ExposureSettings().hourlyIU(uv: .nan), 0)
        XCTAssertEqual(ExposureSettings().hourlyIU(uv: -5), 0)
        XCTAssertEqual(ExposureSettings().medPerSecond(uv: .nan), 0)
        XCTAssertEqual(ExposureSettings().medPerSecond(uv: .infinity), 0)
        XCTAssertEqual(ExposureSettings().medPerSecond(uv: -5), 0)
    }

    func testExactSampleImmediatelyBeforeGapIsPreserved() {
        let samples = [
            UVSample(date: start, uv: 5),
            UVSample(date: start.addingTimeInterval(3600), uv: 6),
            UVSample(date: start.addingTimeInterval(10800), uv: 8)
        ]
        XCTAssertEqual(UVSample.value(at: start.addingTimeInterval(3600), in: samples), 6)
        XCTAssertNil(UVSample.value(at: start.addingTimeInterval(3660), in: samples))
        XCTAssertNil(UVSample.value(at: start.addingTimeInterval(7200), in: samples))
        XCTAssertEqual(UVSample.value(at: start.addingTimeInterval(10800), in: samples), 8)

        let value = ExposureSession(start: start, reminderDate: start, segments: [
            ExposureSegment(start: start, settings: ExposureSettings(), forecast: samples)
        ])
        let hourTotals = value.totals(until: start.addingTimeInterval(3600))
        XCTAssertEqual(hourTotals.coveredSeconds, 3600, accuracy: 0.001)
    }

    func testTrimmedSegmentsPreserveTotalsAndShrinkForecast() {
        let fullForecast = (0...47).map {
            UVSample(date: start.addingTimeInterval(Double($0) * 3600), uv: Double(($0 % 10) + 1))
        }
        let seg1Start = start.addingTimeInterval(15 * 60)
        let seg2Start = start.addingTimeInterval(95 * 60)
        let end = start.addingTimeInterval(150 * 60)
        var session = ExposureSession(start: seg1Start, reminderDate: seg1Start, segments: [
            ExposureSegment(start: seg1Start, settings: ExposureSettings(clothing: .light), forecast: fullForecast),
            ExposureSegment(start: seg2Start, settings: ExposureSettings(clothing: .heavy), forecast: fullForecast)
        ])
        let before = session.totals(until: end)

        var archive = SessionArchive(active: session)
        archive.complete(at: end)
        let completed = archive.completed[0]
        let after = completed.totals(until: end)

        XCTAssertEqual(after.iu, before.iu, accuracy: 0.000001)
        XCTAssertEqual(after.med, before.med, accuracy: 0.000001)
        XCTAssertEqual(after.coveredSeconds, before.coveredSeconds, accuracy: 0.000001)
        XCTAssertLessThanOrEqual(completed.segments[0].forecast.count, 3)
        XCTAssertLessThanOrEqual(completed.segments[1].forecast.count, 3)

        // Also verify live closed-segment trimming keeps the active final segment intact.
        session.trimClosedSegments()
        XCTAssertLessThanOrEqual(session.segments[0].forecast.count, 3)
        XCTAssertEqual(session.segments[1].forecast.count, 48)
    }

    func testWarningAnalyticalSolverMatchesRisingAndFallingRamps() throws {
        // Rising ramp from UV 0 to 10 over 2 hours for Skin Type I (150 min at UV 1 = 9000 UV-seconds).
        let rising = [
            UVSample(date: start, uv: 0),
            UVSample(date: start.addingTimeInterval(3600), uv: 5),
            UVSample(date: start.addingTimeInterval(7200), uv: 10)
        ]
        let risingSession = ExposureSession(start: start, reminderDate: start, segments: [
            ExposureSegment(start: start, settings: ExposureSettings(skin: .type1), forecast: rising)
        ])
        // Integral of (5/3600)*t from 0 to T is (5/7200)*T^2 = 9000 => T = sqrt(9000 * 7200 / 5) = 3600.
        let risingDate = try XCTUnwrap(risingSession.exposureWarningDate(now: start))
        XCTAssertEqual(risingDate.timeIntervalSince(start), 3600, accuracy: 0.01)
        XCTAssertEqual(risingSession.totals(until: risingDate).med, 1.0, accuracy: 0.001)

        // Falling ramp from UV 10 to 0 over 1 hour (18000 UV-seconds available; type I needs 9000).
        let falling = [
            UVSample(date: start, uv: 10),
            UVSample(date: start.addingTimeInterval(3600), uv: 0)
        ]
        let fallingSession = ExposureSession(start: start, reminderDate: start, segments: [
            ExposureSegment(start: start, settings: ExposureSettings(skin: .type1), forecast: falling)
        ])
        let fallingDate = try XCTUnwrap(fallingSession.exposureWarningDate(now: start))
        XCTAssertEqual(fallingSession.totals(until: fallingDate).med, 1.0, accuracy: 0.001)
    }
}
