import SwiftUI

struct ManualExposureSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var vitaminDCalculator: VitaminDCalculator
    @EnvironmentObject var uvService: UVService

    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var selectedClothing: ClothingLevel = .light
    @State private var selectedSunscreen: SunscreenLevel = .none
    @State private var showClothingPicker = false
    @State private var showSunscreenPicker = false
    @State private var calculatedVitaminD: Double = 0
    @State private var hasValidCoverage = false
    @State private var errorMessage: String?
    @State private var uvDataPoints: [(time: Date, uv: Double)] = []

    // Time range limits - only allow today's past times
    private var startTimeRange: ClosedRange<Date> {
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        return min(startOfDay, now)...now
    }

    private var endTimeRange: ClosedRange<Date> {
        let upper = max(startTime, Date())
        return startTime...upper
    }

    private var formattedAmount: String {
        if calculatedVitaminD <= 0 { return "--" }
        if calculatedVitaminD < 1000 { return "\(Int(calculatedVitaminD)) IU" }
        if calculatedVitaminD < 100000 {
            return "\(calculatedVitaminD.formatted(.number.precision(.fractionLength(0)))) IU"
        }
        return String(format: "%.0fK IU", calculatedVitaminD / 1000)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient background to match SessionCompletionSheet
                LinearGradient(
                    colors: [Color(hex: "4a90e2"), Color(hex: "7bb7e5")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        VStack(spacing: 20) {
                            Image(systemName: "sun.max.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.yellow)
                                .symbolEffect(.pulse)
                                .padding(.top, 10)
                        }

                        // Time selection
                        VStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("START TIME")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white.opacity(0.6))
                                    .tracking(1.2)

                                DatePicker("", selection: $startTime, in: startTimeRange, displayedComponents: [.hourAndMinute])
                                    .datePickerStyle(.wheel)
                                    .labelsHidden()
                                    .colorScheme(.dark)
                                    .onChange(of: startTime) { _, newValue in
                                        let now = Date()
                                        if endTime <= newValue {
                                            endTime = min(newValue.addingTimeInterval(300), max(newValue, now))
                                        }
                                        calculateVitaminD()
                                    }
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("END TIME")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white.opacity(0.6))
                                    .tracking(1.2)

                                DatePicker("", selection: $endTime, in: endTimeRange, displayedComponents: [.hourAndMinute])
                                    .datePickerStyle(.wheel)
                                    .labelsHidden()
                                    .colorScheme(.dark)
                                    .onChange(of: endTime) { _, _ in
                                        calculateVitaminD()
                                    }
                            }
                        }
                        .padding()
                        .background(Color.black.opacity(0.2))
                        .cornerRadius(12)

                        // Clothing and Sunscreen selection
                        HStack(spacing: 12) {
                            Button(action: { showClothingPicker.toggle() }) {
                                VStack(spacing: 10) {
                                    Text("CLOTHING")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white.opacity(0.7))
                                        .tracking(1.5)

                                    HStack {
                                        Text(selectedClothing.shortDescription)
                                            .font(.system(size: 16, weight: .medium))

                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 12))
                                    }
                                    .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(Color.black.opacity(0.2))
                                .cornerRadius(15)
                            }
                            .sheet(isPresented: $showClothingPicker) {
                                ClothingPicker(selection: $selectedClothing)
                                    .presentationDetents([.medium])
                                    .presentationDragIndicator(.visible)
                            }
                            .onChange(of: selectedClothing) { _, _ in
                                calculateVitaminD()
                            }

                            Button(action: { showSunscreenPicker.toggle() }) {
                                VStack(spacing: 10) {
                                    Text("SUNSCREEN")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white.opacity(0.7))
                                        .tracking(1.5)

                                    HStack {
                                        Text(selectedSunscreen.description)
                                            .font(.system(size: 16, weight: .medium))

                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 12))
                                    }
                                    .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(Color.black.opacity(0.2))
                                .cornerRadius(15)
                            }
                            .sheet(isPresented: $showSunscreenPicker) {
                                SunscreenPicker(selection: $selectedSunscreen)
                                    .presentationDetents([.medium])
                                    .presentationDragIndicator(.visible)
                            }
                            .onChange(of: selectedSunscreen) { _, _ in
                                calculateVitaminD()
                            }
                        }

                        // Error or zero-UV informational message
                        if let error = errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        if hasValidCoverage && calculatedVitaminD > 0 {
                            if !uvDataPoints.isEmpty {
                                VStack(spacing: 16) {
                                    Text("UV DURING EXPOSURE")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white.opacity(0.6))
                                        .tracking(1.2)

                                    VStack(alignment: .leading, spacing: 8) {
                                        ForEach(uvDataPoints, id: \.time) { point in
                                            HStack {
                                                Text(point.time, style: .time)
                                                    .font(.caption2)
                                                    .foregroundColor(.white.opacity(0.8))
                                                Spacer()
                                                Text("UV: \(String(format: "%.1f", point.uv))")
                                                    .font(.caption2)
                                                    .foregroundColor(.white)
                                            }
                                        }
                                    }
                                    .padding()
                                    .background(Color.black.opacity(0.2))
                                    .cornerRadius(12)
                                }
                                .padding()
                                .background(Color.black.opacity(0.2))
                                .cornerRadius(12)
                            }

                            VStack(spacing: 12) {
                                VStack(spacing: 6) {
                                    Text("VITAMIN D ESTIMATE")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white.opacity(0.6))
                                        .tracking(1.2)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                        .allowsTightening(true)
                                    Text(formattedAmount)
                                        .font(.system(size: 28, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                        .allowsTightening(true)
                                }
                                .frame(maxWidth: .infinity)

                                Button(action: saveSession) {
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 16))
                                        Text("Save Session")
                                            .font(.system(size: 18, weight: .semibold))
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.white.opacity(0.2))
                                    .cornerRadius(15)
                                }
                            }
                            .padding()
                            .background(Color.black.opacity(0.2))
                            .cornerRadius(12)
                        }

                        Button(action: { dismiss() }) {
                            Text("Cancel")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationTitle("Log Past Exposure")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(.clear)
        .onAppear {
            let now = Date()
            selectedClothing = vitaminDCalculator.settings.clothing
            selectedSunscreen = vitaminDCalculator.settings.sunscreen
            startTime = max(Calendar.current.startOfDay(for: now), now.addingTimeInterval(-3600))
            endTime = now
            calculateVitaminD()
        }
        .onChange(of: uvService.snapshot?.updatedAt) { _, _ in
            calculateVitaminD()
        }
    }

    private var entrySettings: ExposureSettings {
        var value = vitaminDCalculator.settings
        value.clothing = selectedClothing
        value.sunscreen = selectedSunscreen
        return value
    }

    private func calculateVitaminD() {
        let now = Date()
        let freshForecast = uvService.lastSuccessfulUpdate.map {
            now.timeIntervalSince($0) <= ForecastRefreshPolicy.maximumAge
        } ?? false
        let samples = freshForecast ? uvService.samples : []
        let session = ExposureSession(
            start: startTime,
            end: endTime,
            reminderDate: endTime,
            segments: [ExposureSegment(start: startTime, settings: entrySettings, forecast: samples)]
        )
        let totals = session.totals(until: endTime)
        guard startTime < endTime, totals.coveredSeconds >= endTime.timeIntervalSince(startTime) - 1 else {
            hasValidCoverage = false
            calculatedVitaminD = 0
            errorMessage = "Choose an interval covered by a current UV forecast. Missing weather data is not estimated."
            uvDataPoints = []
            return
        }
        hasValidCoverage = true
        calculatedVitaminD = totals.iu
        uvDataPoints = samples.filter { $0.date >= startTime && $0.date <= endTime }.map { (time: $0.date, uv: $0.uv) }
        if calculatedVitaminD <= 0 {
            errorMessage = "Forecast UV was 0 during this interval, so estimated vitamin D is 0 IU."
        } else {
            errorMessage = nil
        }
    }

    private func saveSession() {
        let clampedEnd = min(endTime, Date())
        if vitaminDCalculator.addManualSession(start: startTime, end: clampedEnd, settings: entrySettings, forecast: uvService.samples) {
            dismiss()
        } else {
            errorMessage = vitaminDCalculator.errorMessage
        }
    }
}
