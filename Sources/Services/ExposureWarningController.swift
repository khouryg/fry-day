import Foundation
import UserNotifications

enum ExposureWarningKind: String, Equatable {
    case threshold
    case coverage
}

enum ExposureWarningPlan: Equatable {
    case alreadyDueThreshold
    case coverageAlreadyNotified
    case schedule(date: Date, kind: ExposureWarningKind)
}

@MainActor
final class ExposureWarningController {
    private let center = UNUserNotificationCenter.current()
    private let defaults: UserDefaults
    private let identifier = "exposureWarning"
    private let deadlineKey = "exposureWarning.deadline"
    private let sessionKey = "exposureWarning.sessionID"
    private let kindKey = "exposureWarning.kind"
    private var work: Task<Void, Never>?
    private var generation = 0
    private var pendingRequestPermission = false
    private(set) var status: String? {
        didSet {
            if oldValue != status { onStatusChange?(status) }
        }
    }
    var onStatusChange: ((String?) -> Void)?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    nonisolated static func plan(
        session: ExposureSession,
        now: Date,
        storedSessionID: String?,
        storedDeadline: Date?,
        storedKind: String?
    ) -> ExposureWarningPlan {
        let sameSession = storedSessionID == session.id.uuidString
        // Only suppress further warnings when a real threshold warning for this session already became due.
        // Treat missing kind (upgraded from earlier builds) as threshold to avoid duplicate alerts on upgrade.
        let storedKindValue = storedKind.flatMap(ExposureWarningKind.init(rawValue:)) ?? .threshold
        if sameSession, let storedDeadline, storedDeadline <= now, storedKindValue == .threshold {
            return .alreadyDueThreshold
        }

        let incomplete = session.totals(until: now).coveredSeconds < max(0, now.timeIntervalSince(session.start)) - 1
        let predicted = session.exposureWarningDate(now: now)
        // If the estimate cannot reach a threshold within forecast coverage, warn
        // when that coverage ends rather than silently extrapolating old UV values.
        let fallback = session.segments.last?.forecast.last?.date ?? now
        let kind: ExposureWarningKind = (incomplete || predicted == nil) ? .coverage : .threshold
        let date = max(now.addingTimeInterval(1), predicted ?? fallback)

        if kind == .coverage, sameSession, storedKindValue == .coverage,
           let storedDeadline, storedDeadline <= now, date <= storedDeadline.addingTimeInterval(60) {
            return .coverageAlreadyNotified
        }
        return .schedule(date: date, kind: kind)
    }

    func synchronize(session: ExposureSession?, requestPermission: Bool = false) {
        if requestPermission { pendingRequestPermission = true }
        if session == nil || session?.end != nil { pendingRequestPermission = false }
        generation += 1
        let revision = generation
        let previous = work
        work = Task {
            await previous?.value
            guard revision == generation else { return }
            guard let session, session.end == nil else {
                center.removePendingNotificationRequests(withIdentifiers: [identifier])
                status = nil
                return
            }
            let shouldRequest = pendingRequestPermission
            pendingRequestPermission = false
            do {
                if shouldRequest {
                    _ = try await center.requestAuthorization(options: [.alert, .sound])
                }
                let settings = await center.notificationSettings()
                guard revision == generation else { return }
                let now = Date()
                guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
                    center.removePendingNotificationRequests(withIdentifiers: [identifier])
                    // Clear an undelivered future deadline so re-enabling notifications can reschedule cleanly.
                    if defaults.string(forKey: sessionKey) == session.id.uuidString,
                       let storedDeadline = defaults.object(forKey: deadlineKey) as? Date,
                       storedDeadline > now {
                        defaults.removeObject(forKey: deadlineKey)
                        defaults.removeObject(forKey: sessionKey)
                        defaults.removeObject(forKey: kindKey)
                    }
                    status = "Exposure warnings are off. Allow notifications in Settings to receive them."
                    return
                }
                let decision = Self.plan(
                    session: session,
                    now: now,
                    storedSessionID: defaults.string(forKey: sessionKey),
                    storedDeadline: defaults.object(forKey: deadlineKey) as? Date,
                    storedKind: defaults.string(forKey: kindKey)
                )
                switch decision {
                case .alreadyDueThreshold:
                    status = "This session's exposure warning is already due. Delivery depends on notification settings."
                case .coverageAlreadyNotified:
                    status = "UV forecast coverage is limited. Refresh UV data to update exposure warnings."
                case .schedule(let date, let kind):
                    let content = UNMutableNotificationContent()
                    switch kind {
                    case .coverage:
                        content.title = "Check your sun exposure"
                        content.body = "UV forecast coverage is limited. Open Fry Day to refresh. Don't rely on this estimate to avoid sunburn."
                    case .threshold:
                        content.title = "Sun exposure warning"
                        content.body = "Your estimated exposure threshold is due. Seek shade or cover up. This forecast-based warning is not a guarantee against sunburn."
                    }
                    content.sound = .default
                    content.userInfo = ["sessionID": session.id.uuidString]
                    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, date.timeIntervalSinceNow), repeats: false)
                    try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
                    defaults.set(date, forKey: deadlineKey)
                    defaults.set(session.id.uuidString, forKey: sessionKey)
                    defaults.set(kind.rawValue, forKey: kindKey)
                    status = kind == .threshold
                        ? "Best-effort warning scheduled. Forecast changes are applied when the app updates; alerts may be delayed or silenced by iOS."
                        : "UV forecast coverage is limited. A reminder to check your exposure has been scheduled."
                }
            } catch {
                status = "The exposure warning could not be scheduled. Don't rely on an alert for sun protection."
            }
        }
    }
}
