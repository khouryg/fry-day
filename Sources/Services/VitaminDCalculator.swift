import Foundation
import Combine
import UIKit
import WidgetKit

@MainActor
final class VitaminDCalculator: ObservableObject {
    @Published private(set) var archive = SessionArchive()
    @Published private(set) var totals = ExposureTotals()
    @Published private(set) var currentVitaminDRate = 0.0
    @Published var errorMessage: String?
    @Published private(set) var settings = ExposureSettings()
    @Published private(set) var now = Date()
    @Published private(set) var todayTotal = 0.0
    @Published private(set) var estimatedBurnDuration: TimeInterval?
    @Published private(set) var currentUV: Double?
    @Published private(set) var exposureWarningStatus: String?
    @Published private(set) var liveActivityStatus: String?
    @Published private(set) var completed: [ExposureSession] = []
    @Published private(set) var completedTotals: [UUID: ExposureTotals] = [:]
    @Published private(set) var loaded = false

    private let store: SessionFileStore
    private var timer: Timer?
    private var observers: [NSObjectProtocol] = []
    private var forecast: [UVSample] = []
    private var weatherUpdatedAt: Date?
    private let activity = SessionActivityController()
    private let exposureWarning = ExposureWarningController()
    private let shared = UserDefaults(suiteName: "group.com.khouryg.fryday")
    private var lastWidgetUpdate = Date.distantPast
    private var widgetUpdate: Task<Void, Never>?
    private var timerInterval: TimeInterval?
    private var isForeground = UIApplication.shared.applicationState == .active
    private var activeTotals = ExposureTotalsAccumulator()
    private var activeTodayTotals = ExposureTotalsAccumulator()
    private var sessionRevision = 0
    private var historyDirty = true
    private var historyDay: Date?
    private var savedTodayTotal = 0.0
    private var historyContainsFutureEnd = false

    var estimatedBurnTimeText: String {
        guard let seconds = estimatedBurnDuration else { return "—" }
        if seconds < 60 { return "<1 min" }
        // Match the inherited current-rate display, rounded down to whole minutes.
        let minutes = Int(min(seconds / 60, Double(Int.max / 2)))
        return minutes < 60 ? "\(minutes) min" : "\(minutes / 60)h \(minutes % 60)m"
    }

    var active: ExposureSession? { archive.active }
    var isInSun: Bool { active != nil && active?.end == nil }
    var sessionVitaminD: Double { totals.iu }
    var sessionStartTime: Date? { active?.start }
    var hasIncompleteCoverage: Bool {
        guard let active else { return false }
        return (active.end ?? now).timeIntervalSince(active.start) - totals.coveredSeconds > 60
    }

    init(store: SessionFileStore? = nil) {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("FryDay", isDirectory: true)
        self.store = store ?? SessionFileStore(url: directory.appendingPathComponent("sessions.json"))
        exposureWarning.onStatusChange = { [weak self] status in
            self?.exposureWarningStatus = status
        }
        activity.onStatusChange = { [weak self] status in
            self?.liveActivityStatus = status
        }
        removeLegacySessionNotifications()
        reload()
        observers.append(NotificationCenter.default.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                self?.isForeground = false
                self?.timer?.invalidate()
                self?.timer = nil
                self?.timerInterval = nil
                self?.refresh(forceWidget: true)
            }
        })
        observers.append(NotificationCenter.default.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                self?.isForeground = true
                self?.refresh(forceWidget: true)
                self?.startTimer()
                self?.syncActivity(allowStart: false)
                self?.exposureWarning.synchronize(session: self?.active)
            }
        })
        startTimer()
        // Reconcile orphan activities without recreating ones the user dismissed.
        syncActivity(allowStart: false)
    }

    deinit {
        timer?.invalidate()
        observers.forEach(NotificationCenter.default.removeObserver)
    }

    private func rebuildCompletedCache() {
        let sorted = archive.completed.sorted { $0.start > $1.start }
        completed = sorted
        var totalsByID: [UUID: ExposureTotals] = [:]
        totalsByID.reserveCapacity(sorted.count)
        for session in sorted {
            let end = session.end ?? session.start
            totalsByID[session.id] = session.totals(until: end)
        }
        completedTotals = totalsByID
    }

    func reload() {
        do {
            archive = try store.load()
            sessionRevision += 1
            rebuildCompletedCache()
            exposureWarning.synchronize(session: active)
            historyDirty = true
            settings = archive.settings
            loaded = true
            errorMessage = nil
            refresh(forceWidget: true)
        } catch {
            loaded = false
            errorMessage = "Your saved sessions could not be opened. They have been left untouched. Try again after unlocking your device."
        }
    }

    @discardableResult
    private func commit(_ updated: SessionArchive, requestWarningPermission: Bool = false) -> Bool {
        guard loaded else { return false }
        do {
            try store.save(updated)
            let completedChanged = updated.completed != archive.completed
            let activeChanged = updated.active != archive.active
            if completedChanged { historyDirty = true }
            if activeChanged { sessionRevision += 1 }
            archive = updated
            if completedChanged { rebuildCompletedCache() }
            exposureWarning.synchronize(session: active, requestPermission: requestWarningPermission)
            errorMessage = nil
            refresh(forceWidget: true)
            return true
        } catch {
            errorMessage = "The session could not be saved. Please free some storage and try again. Your previous record is unchanged."
            return false
        }
    }

    func startSession() {
        guard loaded else {
            errorMessage = "Your saved sessions could not be opened. Reload saved sessions before starting."
            return
        }
        guard active == nil else {
            errorMessage = "Finish or discard your pending session before beginning a new one."
            return
        }
        let date = Date()
        guard let weatherDate = weatherUpdatedAt,
              date.timeIntervalSince(weatherDate) >= -60,
              date.timeIntervalSince(weatherDate) < 900,
              let uv = ExposureSession.uv(at: date, in: forecast) else {
            errorMessage = "Refresh UV data before beginning a session."
            return
        }
        guard uv > 0 else {
            errorMessage = "Current forecast UV is 0. Wait for daylight before beginning a session."
            return
        }
        var updated = archive
        updated.active = ExposureSession(start: date, reminderDate: date, segments: [ExposureSegment(start: date, settings: settings, forecast: forecast)])
        guard commit(updated, requestWarningPermission: true) else { return }
        syncActivity(allowStart: true)
    }

    func prepareCompletion(sessionID: UUID? = nil) {
        guard let active, active.end == nil, sessionID == nil || active.id == sessionID else { return }
        var updated = archive
        updated.active?.end = max(active.start, Date())
        guard commit(updated) else { return }
        syncActivity(allowStart: false)
    }

    @discardableResult
    func saveSession(end: Date) -> Bool {
        guard let sessionID = active?.id else { return false }
        var updated = archive
        updated.complete(at: min(end, Date()))
        guard commit(updated) else { return false }
        if let saved = archive.completed.first(where: { $0.id == sessionID }) { HealthManager.shared.export(saved) }
        syncActivity(allowStart: false)
        return true
    }

    func continueSession() {
        guard active != nil else { return }
        var updated = archive
        updated.active?.end = nil
        if !forecast.isEmpty, forecast != updated.active?.segments.last?.forecast {
            updated.active?.segments.append(ExposureSegment(start: Date(), settings: settings, forecast: forecast))
            updated.active?.trimClosedSegments()
        }
        guard commit(updated, requestWarningPermission: true) else { return }
        syncActivity(allowStart: true)
    }

    @discardableResult
    func discardSession() -> Bool {
        var updated = archive
        updated.active = nil
        guard commit(updated) else { return false }
        syncActivity(allowStart: false)
        return true
    }

    func deleteSession(id: UUID) {
        var updated = archive
        updated.completed.removeAll { $0.id == id }
        _ = commit(updated)
    }

    @discardableResult
    func addManualSession(start: Date, end: Date, settings: ExposureSettings, forecast: [UVSample]) -> Bool {
        guard loaded else {
            errorMessage = "Your saved sessions could not be opened. Reload saved sessions before saving."
            return false
        }
        guard active == nil else {
            errorMessage = "End your active session before logging a past session."
            return false
        }
        guard start < end else {
            errorMessage = "End time must be after start time."
            return false
        }
        guard end <= Date() else {
            errorMessage = "End time cannot be in the future."
            return false
        }
        let sanitized = UVSample.sanitized(forecast)
        let trimmed = UVSample.trimmed(sanitized, from: start, to: end)
        let session = ExposureSession(start: start, end: end, reminderDate: end, segments: [ExposureSegment(start: start, settings: settings, forecast: trimmed)])
        guard session.totals(until: end).coveredSeconds >= end.timeIntervalSince(start) - 1 else {
            errorMessage = "UV data does not cover the whole interval. Choose a shorter interval or refresh the forecast."
            return false
        }
        var updated = archive
        updated.completed.append(session)
        guard commit(updated) else { return false }
        HealthManager.shared.export(session)
        return true
    }

    func updateSettings(_ newSettings: ExposureSettings) {
        guard newSettings != settings else { return }
        var updated = archive
        if isInSun {
            // Preserve the active session's forecast if settings change after relaunch before weather reloads.
            let activeForecast = forecast.isEmpty ? (updated.active?.segments.last?.forecast ?? []) : forecast
            updated.active?.segments.append(ExposureSegment(start: Date(), settings: newSettings, forecast: activeForecast))
            updated.active?.trimClosedSegments()
        }
        updated.settings = newSettings
        guard commit(updated) else { return }
        settings = newSettings
        refresh(forceWidget: true)
    }

    func updateForecast(_ samples: [UVSample], updatedAt: Date?) {
        let sorted = UVSample.sanitized(samples)
        if sorted.isEmpty {
            forecast = []
            weatherUpdatedAt = nil
            refresh(forceWidget: true)
            syncActivity(allowStart: false)
            return
        }
        if isInSun && sorted != archive.active?.segments.last?.forecast {
            var updated = archive
            // Keep the forecast used for elapsed time; new conditions affect future time only.
            updated.active?.segments.append(ExposureSegment(start: Date(), settings: settings, forecast: sorted))
            updated.active?.trimClosedSegments()
            guard commit(updated) else { return }
        }
        forecast = sorted
        weatherUpdatedAt = updatedAt
        refresh(forceWidget: true)
        syncActivity(allowStart: false)
    }

    private func startTimer() {
        guard isForeground else { return }
        let interval: TimeInterval = isInSun ? 1 : 60
        guard timerInterval != interval || timer == nil else { return }
        timer?.invalidate()
        timerInterval = interval
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
        timer?.tolerance = isInSun ? 0.1 : 5
    }

    func refresh(forceWidget: Bool = false) {
        let previousNow = now
        now = Date()
        if now < previousNow { historyDirty = true }
        totals = active.map { activeTotals.totals(for: $0, until: now, revision: sessionRevision) } ?? ExposureTotals()
        // Enforce the same 24-hour forecast expiry as UVService so UV, burn limit, and rate never diverge.
        let freshForecast = weatherUpdatedAt.map { now.timeIntervalSince($0) <= ForecastRefreshPolicy.maximumAge } ?? false
        let updatedUV = freshForecast ? ExposureSession.uv(at: now, in: forecast) : nil
        if currentUV != updatedUV { currentUV = updatedUV }
        // The card describes today's current rate, not a future warning date that
        // may include an entire night. It is not a remaining-session countdown.
        let updatedBurn = updatedUV.flatMap { settings.estimatedBurnDuration(uv: $0) }
        if estimatedBurnDuration != updatedBurn { estimatedBurnDuration = updatedBurn }
        let day = Calendar.current.startOfDay(for: now)
        if historyDirty || historyDay != day || historyContainsFutureEnd {
            savedTodayTotal = archive.completed.reduce(0) { $0 + $1.totals(until: now, since: day).iu }
            historyContainsFutureEnd = archive.completed.contains { ($0.end ?? $0.start) > now }
            historyDay = day
            historyDirty = false
        }
        let currentToday = active.map {
            day <= $0.start ? totals.iu : activeTodayTotals.totals(for: $0, until: now, since: day, revision: sessionRevision).iu
        } ?? 0
        let total = savedTodayTotal + currentToday
        if todayTotal != total { todayTotal = total }
        let rate = settings.hourlyIU(uv: updatedUV ?? 0)
        if currentVitaminDRate != rate { currentVitaminDRate = rate }
        startTimer()
        guard forceWidget || now.timeIntervalSince(lastWidgetUpdate) >= 15 * 60 else { return }
        // Collapse multiple synchronous changes (save + settings/forecast update) into one write/reload.
        guard widgetUpdate == nil else { return }
        widgetUpdate = Task { [weak self] in
            await Task.yield()
            guard let self else { return }
            self.publishWidgetSnapshot()
            self.widgetUpdate = nil
        }
    }

    private func publishWidgetSnapshot() {
        shared?.set(currentUV, forKey: "currentUV")
        shared?.set(currentVitaminDRate, forKey: "vitaminDRate")
        shared?.set(weatherUpdatedAt, forKey: "weatherUpdatedAt")
        shared?.set(now, forKey: "totalsUpdatedAt")
        shared?.set(isInSun, forKey: "isTracking")
        shared?.set(active?.start, forKey: "sessionStart")
        shared?.set(active?.id.uuidString, forKey: "sessionID")
        shared?.set(todayTotal, forKey: "todaysTotal")
        WidgetCenter.shared.reloadAllTimelines()
        lastWidgetUpdate = now
    }

    private func syncActivity(allowStart: Bool) {
        activity.synchronize(session: active, uv: currentUV, updatedAt: weatherUpdatedAt, allowStart: allowStart)
    }
}
