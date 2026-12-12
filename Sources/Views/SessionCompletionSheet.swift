import SwiftUI

struct SessionCompletionSheet: View {
    @EnvironmentObject var vitaminDCalculator: VitaminDCalculator
    let session: ExposureSession
    private var sessionStartTime: Date { session.start }
    private var endUpperBound: Date { max(sessionStartTime, session.end ?? Date()) }
    @State private var selectedEndTime: Date
    @State private var sessionAmount: Double

    init(session: ExposureSession) {
        self.session = session
        let clampedEnd = max(session.start, session.end ?? Date())
        _selectedEndTime = State(initialValue: clampedEnd)
        _sessionAmount = State(initialValue: session.totals(until: clampedEnd).iu)
    }

    private var sessionDuration: TimeInterval {
        max(0, selectedEndTime.timeIntervalSince(sessionStartTime))
    }

    private var formattedDuration: String {
        let minutes = Int(sessionDuration / 60)
        if minutes < 60 {
            return "\(minutes) min"
        } else {
            let hours = minutes / 60
            let remainingMinutes = minutes % 60
            if remainingMinutes == 0 {
                return "\(hours) hr"
            } else {
                return "\(hours) hr \(remainingMinutes) min"
            }
        }
    }

    private var formattedAmount: String {
        if sessionAmount < 1000 {
            return "\(Int(sessionAmount)) IU"
        } else if sessionAmount < 100000 {
            return "\(sessionAmount.formatted(.number.precision(.fractionLength(0)))) IU"
        } else {
            return String(format: "%.0fK IU", sessionAmount / 1000)
        }
    }

    private var formattedStartTime: String {
        if Calendar.current.isDate(sessionStartTime, inSameDayAs: selectedEndTime) {
            return sessionStartTime.formatted(date: .omitted, time: .shortened)
        }
        return sessionStartTime.formatted(date: .abbreviated, time: .shortened)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient background matching app style (same as ManualExposureSheet)
                LinearGradient(
                    colors: [Color(hex: "4a90e2"), Color(hex: "7bb7e5")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Sun icon with animation
                        Image(systemName: "sun.max.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                            .symbolEffect(.pulse)
                            .padding(.top, 10)

                        // Session stats
                        VStack(spacing: 16) {
                            VStack(spacing: 4) {
                                Text("VITAMIN D ESTIMATE")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white.opacity(0.7))
                                    .tracking(1.2)
                                Text(formattedAmount)
                                    .font(.system(size: 36, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }

                            VStack(spacing: 4) {
                                Text("SESSION DURATION")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white.opacity(0.7))
                                    .tracking(1.2)
                                Text(formattedDuration)
                                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 30)

                        // Time adjustment section
                        VStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("START TIME")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white.opacity(0.6))
                                    .tracking(1.2)
                                Text(formattedStartTime)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color.black.opacity(0.2))
                            .cornerRadius(12)

                            VStack(alignment: .leading, spacing: 8) {
                                Text("END TIME")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white.opacity(0.6))
                                    .tracking(1.2)

                                DatePicker("", selection: $selectedEndTime,
                                           in: sessionStartTime...endUpperBound,
                                           displayedComponents: [.date, .hourAndMinute])
                                    .datePickerStyle(.wheel)
                                    .labelsHidden()
                                    .colorScheme(.dark)
                                    .frame(height: 100)
                                    .onChange(of: selectedEndTime) { _, newValue in
                                        sessionAmount = session.totals(until: newValue).iu
                                    }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color.black.opacity(0.2))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)

                        if let error = vitaminDCalculator.errorMessage {
                            Text(error).font(.caption).foregroundColor(.white).padding(.horizontal)
                        }

                        // Action buttons
                        VStack(spacing: 12) {
                            Button(action: saveSession) {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 18))
                                    Text("Save Session")
                                        .font(.system(size: 18, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(15)
                            }

                            Button(action: {
                                vitaminDCalculator.continueSession()
                            }) {
                                Text("Continue Tracking")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }

                            Button(action: endWithoutSaving) {
                                Text("End and Don't Save")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white.opacity(0.7))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .navigationTitle("Session Complete")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
        }
        .interactiveDismissDisabled()
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        // Keep the sheet background clear to match ManualExposureSheet, avoiding white flash
        .presentationBackground(.clear)
    }

    private func saveSession() {
        _ = vitaminDCalculator.saveSession(end: selectedEndTime)
    }

    private func endWithoutSaving() {
        _ = vitaminDCalculator.discardSession()
    }
}
