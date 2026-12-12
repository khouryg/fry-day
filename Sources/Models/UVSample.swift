import Foundation

struct UVSample: Codable, Equatable {
    var date: Date
    var uv: Double
}

extension UVSample {
    static func sanitized(_ samples: [UVSample]) -> [UVSample] {
        let sorted = samples.compactMap { sample -> UVSample? in
            guard sample.uv.isFinite, sample.date.timeIntervalSince1970.isFinite else { return nil }
            return UVSample(date: sample.date, uv: max(0, sample.uv))
        }.sorted { $0.date < $1.date }
        var unique: [UVSample] = []
        unique.reserveCapacity(sorted.count)
        for sample in sorted {
            if unique.last?.date == sample.date {
                unique[unique.count - 1] = sample
            } else {
                unique.append(sample)
            }
        }
        return unique
    }

    static func trimmed(_ samples: [UVSample], from start: Date, to end: Date) -> [UVSample] {
        guard !samples.isEmpty else { return [] }
        let finish = max(start, end)
        guard finish >= samples[0].date, start <= samples[samples.count - 1].date else { return [] }
        var lower = 0
        for index in samples.indices where samples[index].date <= start {
            lower = index
        }
        var upper = samples.count - 1
        for index in samples.indices where samples[index].date >= finish {
            upper = index
            break
        }
        guard lower <= upper else { return [] }
        return Array(samples[lower...upper])
    }

    static func nextBoundary(after date: Date, in samples: [UVSample]) -> Date? {
        var low = 0
        var high = samples.count
        while low < high {
            let mid = low + (high - low) / 2
            if samples[mid].date <= date {
                low = mid + 1
            } else {
                high = mid
            }
        }
        return low < samples.count ? samples[low].date : nil
    }

    static func value(at date: Date, in samples: [UVSample]) -> Double? {
        guard let first = samples.first, let last = samples.last,
              date >= first.date, date <= last.date else { return nil }
        if date == last.date { return last.uv.isFinite ? max(0, last.uv) : nil }
        var low = 0
        var high = samples.count - 1
        while low < high {
            let mid = low + (high - low + 1) / 2
            if samples[mid].date <= date {
                low = mid
            } else {
                high = mid - 1
            }
        }
        let a = samples[low]
        // Exact sample timestamps remain valid even when followed by a forecast gap (> 1 hour).
        if a.date == date { return a.uv.isFinite ? max(0, a.uv) : nil }
        guard low + 1 < samples.count else { return nil }
        let b = samples[low + 1]
        let duration = b.date.timeIntervalSince(a.date)
        guard duration > 0, duration <= 3700, a.uv.isFinite, b.uv.isFinite else { return nil }
        let av = max(0, a.uv), bv = max(0, b.uv)
        return max(0, av + (bv - av) * date.timeIntervalSince(a.date) / duration)
    }
}
