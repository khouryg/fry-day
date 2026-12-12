import Foundation

struct ForegroundRefreshPolicy {
    private(set) var lastAttempt: Date?
    private(set) var failureCount = 0
    private(set) var retryAfter: Date?

    func shouldFetch(now: Date, updatedAt: Date?, nearby: Bool, hasCoverage: Bool,
                     isTracking: Bool, force: Bool = false) -> Bool {
        if force { return true }
        // Ignore stale future timestamps caused by a backward system clock adjustment.
        if let retryAfter, now < retryAfter, retryAfter.timeIntervalSince(now) <= 900 { return false }
        // Bound automatic requests even when multiple location callbacks arrive while traveling.
        if let lastAttempt, now >= lastAttempt, now.timeIntervalSince(lastAttempt) < 60 { return false }
        let interval: TimeInterval = isTracking ? 300 : 600
        let stale = updatedAt.map { updated in
            updated.timeIntervalSince(now) > 60 || now.timeIntervalSince(updated) >= interval
        } ?? true
        return !nearby || !hasCoverage || stale
    }
    mutating func began(at date: Date) { lastAttempt = date }
    mutating func succeeded() { failureCount = 0; retryAfter = nil }
    mutating func failed(at date: Date) {
        failureCount = min(failureCount + 1, 5)
        retryAfter = date.addingTimeInterval(min(900, 60 * pow(2, Double(failureCount - 1))))
    }
}
