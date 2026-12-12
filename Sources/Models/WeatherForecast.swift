import Foundation

struct CloudSample: Codable, Equatable {
    var date: Date
    var cover: Double
}

struct WeatherSnapshot: Codable {
    var latitude: Double
    var longitude: Double
    var updatedAt: Date
    var samples: [UVSample]
    var maxUV: Double
    var sunrise: Date?
    var sunset: Date?
    var tomorrowSunrise: Date?
    var tomorrowSunset: Date?
    var tomorrowMaxUV: Double?
    var cloudCover: Double?
    var altitude: Double?
    var cloudSamples: [CloudSample]? = nil

    func cloudCover(at date: Date) -> Double? {
        if let cloudSamples, !cloudSamples.isEmpty {
            guard date.timeIntervalSince(updatedAt) <= ForecastRefreshPolicy.maximumAge,
                  let first = cloudSamples.first, let last = cloudSamples.last,
                  date >= first.date, date <= last.date else { return nil }
            if date == last.date { return last.cover.isFinite ? min(100, max(0, last.cover)) : nil }
            var low = 0
            var high = cloudSamples.count - 1
            while low < high {
                let mid = low + (high - low + 1) / 2
                if cloudSamples[mid].date <= date { low = mid } else { high = mid - 1 }
            }
            let a = cloudSamples[low]
            if a.date == date { return a.cover.isFinite ? min(100, max(0, a.cover)) : nil }
            guard low + 1 < cloudSamples.count else { return nil }
            let b = cloudSamples[low + 1]
            let span = b.date.timeIntervalSince(a.date)
            guard span > 0, span <= 3700, a.cover.isFinite, b.cover.isFinite else { return nil }
            let value = a.cover + (b.cover - a.cover) * date.timeIntervalSince(a.date) / span
            return min(100, max(0, value))
        }
        guard let cloudCover, cloudCover.isFinite else { return nil }
        return min(100, max(0, cloudCover))
    }
}

enum MoonPhase {
    // Approximate synodic phase; no network request or fabricated fallback.
    static func iconName(at date: Date = Date()) -> String {
        let days = date.timeIntervalSince1970 / 86400 - 10962.75972
        let phase = (days / 29.530588853).truncatingRemainder(dividingBy: 1)
        let index = Int(((phase + 1).truncatingRemainder(dividingBy: 1) * 8).rounded()) % 8
        return [
            "moonphase.new.moon",
            "moonphase.waxing.crescent",
            "moonphase.first.quarter",
            "moonphase.waxing.gibbous",
            "moonphase.full.moon",
            "moonphase.waning.gibbous",
            "moonphase.last.quarter",
            "moonphase.waning.crescent"
        ][index]
    }
}

private struct ForecastResponse: Decodable {
    struct Hourly: Decodable {
        var time: [Double]
        var uv_index: [Double?]
        var cloud_cover: [Double?]?
    }
    struct Daily: Decodable {
        var uv_index_max: [Double?]
        var sunrise: [Double?]
        var sunset: [Double?]
    }
    var hourly: Hourly
    var daily: Daily
}

enum WeatherClient {
    private static let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 20
        return URLSession(configuration: config)
    }()

    static func fetch(latitude: Double, longitude: Double, altitude: Double? = nil) async throws -> WeatherSnapshot {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        // Epoch timestamps avoid phone/API timezone disagreement and DST indexing bugs.
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "hourly", value: "uv_index,cloud_cover"),
            URLQueryItem(name: "daily", value: "uv_index_max,sunrise,sunset"),
            URLQueryItem(name: "timezone", value: TimeZone.current.identifier),
            URLQueryItem(name: "timeformat", value: "unixtime"),
            URLQueryItem(name: "forecast_days", value: "2")
        ]
        var request = URLRequest(url: components.url!)
        request.timeoutInterval = 15
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
        try Task.checkCancellation()
        return try decode(data: data, latitude: latitude, longitude: longitude, altitude: altitude, now: Date())
    }

    static func decode(data: Data, latitude: Double, longitude: Double, altitude: Double? = nil, now: Date = Date()) throws -> WeatherSnapshot {
        let decoded = try JSONDecoder().decode(ForecastResponse.self, from: data)
        guard decoded.hourly.time.count == decoded.hourly.uv_index.count else { throw URLError(.cannotParseResponse) }
        // Null values remain gaps. Interpolation rejects missing intervals over one hour.
        let rawSamples = zip(decoded.hourly.time, decoded.hourly.uv_index).compactMap { timestamp, uv -> UVSample? in
            guard let uv, uv.isFinite, timestamp.isFinite else { return nil }
            return UVSample(date: Date(timeIntervalSince1970: timestamp), uv: max(0, uv))
        }
        let samples = UVSample.sanitized(rawSamples)
        guard samples.count > 1, UVSample.value(at: now, in: samples) != nil else { throw URLError(.cannotParseResponse) }

        func validDate(_ values: [Double?], index: Int = 0) -> Date? {
            guard values.indices.contains(index), let value = values[index], value.isFinite else { return nil }
            return Date(timeIntervalSince1970: value)
        }
        func validUV(_ values: [Double?], index: Int) -> Double? {
            guard values.indices.contains(index), let value = values[index], value.isFinite else { return nil }
            return max(0, value)
        }

        let cloudSamples: [CloudSample]?
        if let clouds = decoded.hourly.cloud_cover, clouds.count == decoded.hourly.time.count {
            let parsed = zip(decoded.hourly.time, clouds).compactMap { timestamp, cover -> CloudSample? in
                guard let cover, cover.isFinite, timestamp.isFinite else { return nil }
                return CloudSample(date: Date(timeIntervalSince1970: timestamp), cover: min(100, max(0, cover)))
            }.sorted { $0.date < $1.date }
            var unique: [CloudSample] = []
            unique.reserveCapacity(parsed.count)
            for item in parsed {
                if unique.last?.date == item.date { unique[unique.count - 1] = item } else { unique.append(item) }
            }
            cloudSamples = unique.isEmpty ? nil : unique
        } else {
            cloudSamples = nil
        }

        var result = WeatherSnapshot(
            latitude: latitude,
            longitude: longitude,
            updatedAt: now,
            samples: samples,
            maxUV: validUV(decoded.daily.uv_index_max, index: 0) ?? 0,
            sunrise: validDate(decoded.daily.sunrise),
            sunset: validDate(decoded.daily.sunset),
            tomorrowSunrise: validDate(decoded.daily.sunrise, index: 1),
            tomorrowSunset: validDate(decoded.daily.sunset, index: 1),
            tomorrowMaxUV: validUV(decoded.daily.uv_index_max, index: 1),
            cloudCover: nil,
            altitude: altitude.flatMap { $0.isFinite ? $0 : nil },
            cloudSamples: cloudSamples
        )
        result.cloudCover = result.cloudCover(at: now)
        return result
    }
}

// Pure policy shared by app/extension tests. Timeline entries do not make network requests.
enum ForecastRefreshPolicy {
    static let refreshInterval: TimeInterval = 3 * 3600
    static let maximumAge: TimeInterval = 24 * 3600
    static func shouldRefresh(now: Date, updatedAt: Date, lastAttempt: Date?) -> Bool {
        let stale = now < updatedAt || now.timeIntervalSince(updatedAt) >= refreshInterval
        let attemptElapsed = lastAttempt.map { now < $0 || now.timeIntervalSince($0) >= refreshInterval } ?? true
        return stale && attemptElapsed
    }
    static func uv(at date: Date, snapshot: WeatherSnapshot) -> Double? {
        guard date.timeIntervalSince(snapshot.updatedAt) <= maximumAge else { return nil }
        return UVSample.value(at: date, in: snapshot.samples)
    }
    static func timelineDates(from date: Date) -> [Date] {
        (0...96).map { date.addingTimeInterval(Double($0) * 15 * 60) }
    }
}
