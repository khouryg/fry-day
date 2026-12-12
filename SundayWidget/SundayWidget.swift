import WidgetKit
import SwiftUI
import ActivityKit
import Foundation

private struct SharedWidgetState {
    let totalsUpdatedAt: Date?
    let todaysTotal: Double
    let isTracking: Bool
    let locationName: String
    let sessionID: String?

    static func load() -> SharedWidgetState {
        let shared = UserDefaults(suiteName: "group.com.khouryg.fryday")
        return SharedWidgetState(
            totalsUpdatedAt: shared?.object(forKey: "totalsUpdatedAt") as? Date,
            todaysTotal: shared?.double(forKey: "todaysTotal") ?? 0,
            isTracking: shared?.bool(forKey: "isTracking") ?? false,
            locationName: shared?.string(forKey: "locationName") ?? "",
            sessionID: shared?.string(forKey: "sessionID")
        )
    }
}

private func widgetGradientColors(for date: Date) -> [Color] {
    let hour = Calendar.current.component(.hour, from: date)
    let minute = Calendar.current.component(.minute, from: date)
    let timeProgress = Double(hour) + Double(minute) / 60.0

    if timeProgress < 5 || timeProgress > 22 {
        return [Color(hex: "0f1c3d"), Color(hex: "0a1228")]
    } else if timeProgress < 8 {
        return [Color(hex: "ee9b7a"), Color(hex: "fdb095")]
    } else if timeProgress < 10 {
        return [Color(hex: "fdb095"), Color(hex: "87ceeb")]
    } else if timeProgress < 17 {
        return [Color(hex: "4a90e2"), Color(hex: "7bb7e5")]
    } else if timeProgress < 19 {
        return [Color(hex: "87ceeb"), Color(hex: "fdb095")]
    } else if timeProgress < 20.5 {
        return [Color(hex: "ee9b7a"), Color(hex: "c44569")]
    } else {
        return [Color(hex: "c44569"), Color(hex: "6a4c93")]
    }
}

private func formatWidgetNumber(_ value: Double) -> String {
    if value < 1000 {
        return "\(Int(value))"
    } else if value < 10000 {
        return value.formatted(.number.precision(.fractionLength(0)))
    } else {
        return String(format: "%.0fK", value / 1000)
    }
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        makeEntry(at: Date(), forecast: nil, state: SharedWidgetState(totalsUpdatedAt: nil, todaysTotal: 0, isTracking: false, locationName: "", sessionID: nil))
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        Task {
            let state = SharedWidgetState.load()
            let forecast = await WidgetForecastLoader.shared.cached()
            completion(makeEntry(at: Date(), forecast: forecast, state: state))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        Task {
            let forecast = await WidgetForecastLoader.shared.forecast()
            let state = SharedWidgetState.load()
            let now = Date()
            let entries = ForecastRefreshPolicy.timelineDates(from: now).map { makeEntry(at: $0, forecast: forecast, state: state) }
            // iOS controls delivery. Existing entries remain useful if the refresh is delayed.
            let refresh = now.addingTimeInterval(ForecastRefreshPolicy.refreshInterval + Double.random(in: 0...300))
            completion(Timeline(entries: entries, policy: .after(refresh)))
        }
    }

    private func makeEntry(at date: Date, forecast: WeatherSnapshot?, state: SharedWidgetState) -> SimpleEntry {
        let today = state.totalsUpdatedAt.map { Calendar.current.isDate($0, inSameDayAs: date) } ?? false
        let uv = forecast.flatMap { ForecastRefreshPolicy.uv(at: date, snapshot: $0) }
        return SimpleEntry(
            date: date,
            uvIndex: uv ?? 0,
            todaysTotal: today ? state.todaysTotal : 0,
            isTracking: state.isTracking,
            locationName: state.locationName,
            altitude: forecast?.altitude ?? 0,
            cloudCover: forecast?.cloudCover(at: date) ?? 0,
            isStale: uv == nil,
            sessionID: state.sessionID,
            forecastUpdatedAt: forecast?.updatedAt
        )
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let uvIndex: Double
    let todaysTotal: Double
    let isTracking: Bool
    let locationName: String
    let altitude: Double
    let cloudCover: Double
    var isStale: Bool = false
    var sessionID: String? = nil
    var forecastUpdatedAt: Date? = nil
}

struct SundayWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            Text("Not Supported")
        }
    }
}

struct SmallWidgetView: View {
    let entry: Provider.Entry

    var body: some View {
        VStack {
            VStack(spacing: 8) {
                VStack(spacing: 2) {
                    Text("UV · Open-Meteo")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    Text(entry.isStale ? "—" : String(format: "%.1f", entry.uvIndex))
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(spacing: 2) {
                    Text("TODAY")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    Text(formatWidgetNumber(entry.todaysTotal))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    Text("IU est.")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.7))
                }

                if entry.isTracking {
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.yellow)
                }
            }

            Spacer()

            if !entry.locationName.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 9))
                        .foregroundColor(.white.opacity(0.6))
                    Text(entry.locationName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(1)
                    Spacer()
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: widgetGradientColors(for: entry.date),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

struct MediumWidgetView: View {
    let entry: Provider.Entry

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 0) {
                    HStack(alignment: .top, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("UV · Open-Meteo")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            Text(entry.isStale ? "—" : String(format: "%.1f", entry.uvIndex))
                                .font(.system(size: 48, weight: .bold))
                                .foregroundColor(.white)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("TODAY")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.white.opacity(0.7))
                                HStack(spacing: 2) {
                                    Text(formatWidgetNumber(entry.todaysTotal))
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text("IU est.")
                                        .font(.system(size: 11))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                            }

                            if let updated = entry.forecastUpdatedAt {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("FORECAST").font(.system(size: 10, weight: .bold)).foregroundColor(.white.opacity(0.6))
                                    if Calendar.current.isDate(updated, inSameDayAs: entry.date) {
                                        Text(updated, style: .time).font(.system(size: 14, weight: .medium)).foregroundColor(.white.opacity(0.8))
                                    } else {
                                        Text(updated.formatted(date: .abbreviated, time: .shortened))
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(.white.opacity(0.8))
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.8)
                                    }
                                }
                            }
                        }
                    }

                    Spacer()

                    if entry.uvIndex > 0 || entry.isTracking {
                        Link(destination: URL(string: entry.isTracking ? "fryday://end?session=\(entry.sessionID ?? "")" : "fryday://session")!) {
                            VStack(spacing: 4) {
                                Image(systemName: entry.isTracking ? "stop.circle.fill" : "sun.max.circle.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(.white)
                                Text(entry.isTracking ? "End" : "Open")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                    } else if entry.isStale {
                        Link(destination: URL(string: "fryday://session")!) {
                            VStack(spacing: 4) {
                                Image(systemName: "arrow.clockwise.circle")
                                    .font(.system(size: 44))
                                    .foregroundColor(.white.opacity(0.8))
                                Text("Refresh UV")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                    } else {
                        VStack(spacing: 4) {
                            Image(systemName: MoonPhase.iconName(at: entry.date))
                                .font(.system(size: 44))
                                .foregroundColor(.white.opacity(0.8))
                                .symbolRenderingMode(.hierarchical)
                            Text("Night")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                }

                Spacer()

                HStack(spacing: 12) {
                    if !entry.locationName.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 9))
                                .foregroundColor(.white.opacity(0.6))
                            Text(entry.locationName)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .layoutPriority(0)
                        }
                        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                    }

                    if entry.altitude > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up.to.line")
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.6))
                            Text("\(Int(entry.altitude))m")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .layoutPriority(1)
                    }

                    if entry.cloudCover > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "cloud.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.6))
                            Text("\(Int(entry.cloudCover))%")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .layoutPriority(1)
                    }
                }
                .padding(.top, 6)
            }
            .padding(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: widgetGradientColors(for: entry.date),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

@main
struct SundayWidgetBundle: WidgetBundle {
    var body: some Widget {
        SundayWidget()
        SunSessionLiveActivity()
    }
}

struct SundayWidget: Widget {
    let kind: String = "SundayWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            SundayWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Fry Day")
        .description("UV forecasts and estimated sun exposure")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct SunSessionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SunSessionAttributes.self) { context in
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Fry Day", systemImage: "sun.max.fill").font(.headline).foregroundStyle(.orange)
                    Spacer()
                    Text(context.attributes.startedAt, style: .timer)
                        .font(.title2.monospacedDigit())
                        .foregroundStyle(.white)
                }
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Sun session running")
                            .font(.subheadline)
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Link(destination: endURL(context.attributes)) {
                        Label("End", systemImage: "stop.fill").font(.headline).padding(.horizontal, 16).padding(.vertical, 10)
                            .background(.orange, in: Capsule()).foregroundStyle(.black)
                    }
                }
                if !context.isStale, let uv = context.state.uv {
                    Text("Open-Meteo forecast UV \(uv, specifier: "%.1f")")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
            .padding()
            .environment(\.colorScheme, .dark)
            .activityBackgroundTint(Color(red: 0.09, green: 0.11, blue: 0.14))
            .activitySystemActionForegroundColor(.orange)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Label("Fry Day", systemImage: "sun.max.fill").foregroundStyle(.orange) }
                DynamicIslandExpandedRegion(.trailing) { Text(context.attributes.startedAt, style: .timer).monospacedDigit() }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Spacer()
                        Link("End session", destination: endURL(context.attributes)).foregroundStyle(.orange)
                    }
                }
            } compactLeading: {
                Image(systemName: "sun.max.fill").foregroundStyle(.orange)
            } compactTrailing: {
                Text(context.attributes.startedAt, style: .timer)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .multilineTextAlignment(.trailing)
                    .frame(minWidth: 36, maxWidth: 64, alignment: .trailing)
            } minimal: {
                Image(systemName: "sun.max.fill").foregroundStyle(.orange)
            }
            .widgetURL(URL(string: "fryday://session"))
            .keylineTint(.orange)
        }
    }

    private func endURL(_ attributes: SunSessionAttributes) -> URL {
        URL(string: "fryday://end?session=\(attributes.sessionID.uuidString)")!
    }
}
