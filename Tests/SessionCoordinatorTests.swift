#if canImport(FryDay)
import XCTest
import CoreLocation
@testable import FryDay

final class SessionCoordinatorTests: XCTestCase {
    @MainActor
    func testScreenshotBurnEstimatesFollowSelectedSkinAndUnroundedUV() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SessionFileStore(url: folder.appendingPathComponent("sessions.json"))
        let coordinator = VitaminDCalculator(store: store)
        let now = Date()
        func setUV(_ uv: Double) {
            coordinator.updateForecast([
                UVSample(date: now.addingTimeInterval(-60), uv: uv),
                UVSample(date: now.addingTimeInterval(3600), uv: uv)
            ], updatedAt: now)
        }

        // Representative raw values consistent with the screenshots, not device logs.
        // Both round to 0.4 on the card, but the calculation retains full precision.
        XCTAssertEqual(String(format: "%.1f", 0.4275), "0.4")
        XCTAssertEqual(String(format: "%.1f", 0.4353), "0.4")
        coordinator.updateSettings(ExposureSettings(clothing: .moderate, skin: .type3))
        setUV(0.4275)
        XCTAssertEqual(coordinator.estimatedBurnTimeText, "16h 34m")

        // Changing Light to Fair must immediately change the card and persist.
        coordinator.updateSettings(ExposureSettings(clothing: .moderate, skin: .type2))
        XCTAssertEqual(coordinator.estimatedBurnTimeText, "9h 44m")
        XCTAssertEqual(try store.load().settings.skin, .type2)
        coordinator.reload()
        XCTAssertEqual(coordinator.settings.skin, .type2)
        XCTAssertEqual(coordinator.estimatedBurnTimeText, "9h 44m")

        // The Sun Day screenshot is also reproduced by the same inherited formula.
        coordinator.updateSettings(ExposureSettings(clothing: .light, skin: .type2))
        setUV(0.4353)
        XCTAssertEqual(coordinator.estimatedBurnTimeText, "9h 34m")
    }

    @MainActor
    func testTodayCacheUpdatesAfterManualSaveDeleteAndReload() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SessionFileStore(url: folder.appendingPathComponent("sessions.json"))
        let coordinator = VitaminDCalculator(store: store)
        let now = Date(), day = Calendar.current.startOfDay(for: now)
        let end = now.addingTimeInterval(-0.1), start = max(day, end.addingTimeInterval(-60))
        let forecast = [UVSample(date: start, uv: 5), UVSample(date: now, uv: 5)]
        XCTAssertTrue(coordinator.addManualSession(start: start, end: end, settings: ExposureSettings(), forecast: forecast))
        let saved = try XCTUnwrap(coordinator.completed.first)
        let expected = saved.totals(until: end).iu
        XCTAssertEqual(coordinator.completedTotals[saved.id]?.iu ?? -1, expected, accuracy: 0.000001)
        XCTAssertEqual(coordinator.todayTotal, expected, accuracy: 0.000001)
        coordinator.refresh()
        XCTAssertEqual(coordinator.todayTotal, expected, accuracy: 0.000001)
        coordinator.reload()
        XCTAssertEqual(coordinator.todayTotal, expected, accuracy: 0.000001)
        coordinator.deleteSession(id: saved.id)
        XCTAssertEqual(coordinator.todayTotal, 0)
        XCTAssertNil(coordinator.completedTotals[saved.id])
    }

    @MainActor
    func testSavingPendingSessionDoesNotDoubleCountCachedTotal() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SessionFileStore(url: folder.appendingPathComponent("sessions.json"))
        let now = Date(), start = now.addingTimeInterval(-60)
        let pending = ExposureSession(start: start, end: now, reminderDate: now,
            segments: [ExposureSegment(start: start, settings: ExposureSettings(),
                forecast: [UVSample(date: start, uv: 5), UVSample(date: now, uv: 5)])])
        try store.save(SessionArchive(active: pending))
        let coordinator = VitaminDCalculator(store: store)
        let before = coordinator.todayTotal
        XCTAssertTrue(coordinator.saveSession(end: now))
        XCTAssertNil(coordinator.active)
        XCTAssertEqual(coordinator.completed.count, 1)
        XCTAssertEqual(coordinator.todayTotal, before, accuracy: 0.000001)
        XCTAssertFalse(coordinator.saveSession(end: now))
        XCTAssertEqual(coordinator.todayTotal, before, accuracy: 0.000001)
    }

    @MainActor
    func testUpdateSettingsAfterReloadPreservesActiveForecastCoverage() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SessionFileStore(url: folder.appendingPathComponent("sessions.json"))
        let now = Date(), start = now.addingTimeInterval(-600)
        let samples = (0...4).map { UVSample(date: start.addingTimeInterval(Double($0) * 3600), uv: 6) }
        let running = ExposureSession(start: start, reminderDate: start, segments: [
            ExposureSegment(start: start, settings: ExposureSettings(clothing: .light), forecast: samples)
        ])
        try store.save(SessionArchive(settings: ExposureSettings(clothing: .light), active: running))

        // Fresh coordinator has an empty in-memory forecast until UVService fetches.
        let coordinator = VitaminDCalculator(store: store)
        coordinator.updateSettings(ExposureSettings(clothing: .heavy))
        let active = try XCTUnwrap(coordinator.active)
        XCTAssertEqual(active.segments.count, 2)
        XCTAssertEqual(active.segments.last?.forecast, samples)

        // Updating with unchanged settings must not append another segment.
        coordinator.updateSettings(ExposureSettings(clothing: .heavy))
        XCTAssertEqual(coordinator.active?.segments.count, 2)

        // Receiving the identical forecast after relaunch must not append another segment.
        coordinator.updateForecast(samples, updatedAt: now)
        XCTAssertEqual(coordinator.active?.segments.count, 2)
    }

    @MainActor
    func testEmptyOrExpiredForecastClearsCurrentUVAndBurnLimit() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SessionFileStore(url: folder.appendingPathComponent("sessions.json"))
        let coordinator = VitaminDCalculator(store: store)
        let now = Date()
        let samples = [UVSample(date: now.addingTimeInterval(-60), uv: 5), UVSample(date: now.addingTimeInterval(3600), uv: 5)]

        coordinator.updateForecast(samples, updatedAt: now)
        XCTAssertNotNil(coordinator.currentUV)
        XCTAssertNotNil(coordinator.estimatedBurnDuration)

        // Clearing forecast (e.g. moved >25 km) clears both currentUV and burn duration.
        coordinator.updateForecast([], updatedAt: nil)
        XCTAssertNil(coordinator.currentUV)
        XCTAssertNil(coordinator.estimatedBurnDuration)

        // Forecast older than 24h must also clear currentUV and burn duration.
        coordinator.updateForecast(samples, updatedAt: now.addingTimeInterval(-25 * 3600))
        XCTAssertNil(coordinator.currentUV)
        XCTAssertNil(coordinator.estimatedBurnDuration)
    }

    @MainActor
    func testPrepareCompletionClampsBackwardClockAndContinueAdoptsNewForecast() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SessionFileStore(url: folder.appendingPathComponent("sessions.json"))
        let now = Date()
        let futureStart = now.addingTimeInterval(300)
        let oldSamples = [UVSample(date: futureStart, uv: 4), UVSample(date: futureStart.addingTimeInterval(3600), uv: 4)]
        let running = ExposureSession(start: futureStart, reminderDate: futureStart, segments: [
            ExposureSegment(start: futureStart, settings: ExposureSettings(), forecast: oldSamples)
        ])
        try store.save(SessionArchive(active: running))

        let coordinator = VitaminDCalculator(store: store)
        coordinator.prepareCompletion()
        let paused = try XCTUnwrap(coordinator.active)
        XCTAssertGreaterThanOrEqual(try XCTUnwrap(paused.end), paused.start)

        // New forecast arrives while paused; continuing should adopt it in a new segment.
        let newSamples = [UVSample(date: now.addingTimeInterval(-60), uv: 8), UVSample(date: now.addingTimeInterval(3600), uv: 8)]
        coordinator.updateForecast(newSamples, updatedAt: now)
        coordinator.continueSession()
        let resumed = try XCTUnwrap(coordinator.active)
        XCTAssertNil(resumed.end)
        XCTAssertEqual(resumed.segments.last?.forecast, newSamples)
    }

    func testExposureWarningCoverageNoticeDoesNotLockOutThresholdWarning() {
        let start = Date(timeIntervalSince1970: 1_789_812_000)
        let shortForecast = [UVSample(date: start, uv: 2), UVSample(date: start.addingTimeInterval(600), uv: 2)]
        let limitedSession = ExposureSession(start: start, reminderDate: start, segments: [
            ExposureSegment(start: start, settings: ExposureSettings(skin: .type3), forecast: shortForecast)
        ])

        // Coverage notice fires at start + 600; still limited at start + 610 -> avoid spamming.
        let stillLimited = ExposureWarningController.plan(
            session: limitedSession,
            now: start.addingTimeInterval(610),
            storedSessionID: limitedSession.id.uuidString,
            storedDeadline: start.addingTimeInterval(600),
            storedKind: ExposureWarningKind.coverage.rawValue
        )
        XCTAssertEqual(stillLimited, .coverageAlreadyNotified)

        // User refreshes forecast with full coverage -> must schedule real threshold warning.
        var refreshedSession = limitedSession
        let fullForecast = (0...4).map { UVSample(date: start.addingTimeInterval(Double($0) * 3600), uv: 8) }
        refreshedSession.segments = [ExposureSegment(start: start, settings: ExposureSettings(skin: .type3), forecast: fullForecast)]
        let recovered = ExposureWarningController.plan(
            session: refreshedSession,
            now: start.addingTimeInterval(610),
            storedSessionID: refreshedSession.id.uuidString,
            storedDeadline: start.addingTimeInterval(600),
            storedKind: ExposureWarningKind.coverage.rawValue
        )
        if case .schedule(_, let kind) = recovered {
            XCTAssertEqual(kind, .threshold)
        } else {
            XCTFail("Expected threshold warning after forecast recovery, got \(recovered)")
        }

        // Once a threshold warning (or legacy nil-kind warning) is past due, suppress re-alerting.
        let thresholdDue = ExposureWarningController.plan(
            session: refreshedSession,
            now: start.addingTimeInterval(4000),
            storedSessionID: refreshedSession.id.uuidString,
            storedDeadline: start.addingTimeInterval(3500),
            storedKind: ExposureWarningKind.threshold.rawValue
        )
        XCTAssertEqual(thresholdDue, .alreadyDueThreshold)

        let legacyDue = ExposureWarningController.plan(
            session: refreshedSession,
            now: start.addingTimeInterval(4000),
            storedSessionID: refreshedSession.id.uuidString,
            storedDeadline: start.addingTimeInterval(3500),
            storedKind: nil
        )
        XCTAssertEqual(legacyDue, .alreadyDueThreshold)
    }

    @MainActor
    func testUVServiceCacheFreshnessWinterAndTomorrowLabels() throws {
        let suiteName = "com.khouryg.fryday.test.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let cacheURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: cacheURL) }

        let now = Date()
        let location = CLLocation(latitude: 34.0, longitude: -118.2)

        // Before any snapshot exists, isVitaminDWinter must be false and displayMaxUV nil.
        let emptyService = UVService(defaults: defaults, cacheURL: cacheURL) { _ in
            throw URLError(.notConnectedToInternet)
        }
        XCTAssertFalse(emptyService.isVitaminDWinter)
        XCTAssertNil(emptyService.displayMaxUV)
        XCTAssertNil(emptyService.currentCloudCover)

        // Seed a fresh cached snapshot (2 minutes old) from yesterday's sunset perspective:
        // sunset in the past, tomorrowSunrise/tomorrowSunset set to TODAY (not tomorrow!).
        let todayStart = Calendar.current.startOfDay(for: now)
        let cached = WeatherSnapshot(
            latitude: 34.0,
            longitude: -118.2,
            updatedAt: now.addingTimeInterval(-120),
            samples: [
                UVSample(date: now.addingTimeInterval(-3600), uv: 4),
                UVSample(date: now.addingTimeInterval(3600), uv: 6)
            ],
            maxUV: 7,
            sunrise: todayStart.addingTimeInterval(-18 * 3600),
            sunset: todayStart.addingTimeInterval(-5 * 3600),
            tomorrowSunrise: todayStart.addingTimeInterval(1),
            tomorrowSunset: max(now.addingTimeInterval(60), todayStart.addingTimeInterval(23 * 3600)),
            tomorrowMaxUV: 8,
            cloudCover: 25
        )
        try JSONEncoder().encode(cached).write(to: cacheURL)

        var fetchCount = 0
        let service = UVService(defaults: defaults, cacheURL: cacheURL) { _ in
            fetchCount += 1
            throw URLError(.notConnectedToInternet)
        }
        service.fetchUVData(for: location, force: false, isTracking: false)
        // Fresh cache must be reused without setting isOfflineMode or hitting the network.
        XCTAssertEqual(fetchCount, 0)
        XCTAssertFalse(service.isOfflineMode)
        XCTAssertNotNil(service.currentUV)
        // Because tomorrowSunrise/tomorrowSunset fall on TODAY, isDisplayingTomorrow must be false.
        XCTAssertFalse(service.isDisplayingTomorrow)
        XCTAssertEqual(service.displayMaxUV, 8)
    }
}
#endif
