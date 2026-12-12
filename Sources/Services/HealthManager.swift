import Foundation
import HealthKit

@MainActor
final class HealthManager: ObservableObject {
    static let shared = HealthManager()
    @Published var lastError: String?
    @Published private(set) var exportStatus: String?
    @Published private(set) var exportEnabled = UserDefaults.standard.bool(forKey: "exportSunEstimatesToHealth")
    @Published private(set) var requestingExport = false
    @Published private(set) var sessionExportFeedback: [UUID: String] = [:]
    private var exportWork: Task<Void, Never>?
    private var exportToggleGeneration = 0
    private let vitaminD = HKQuantityType.quantityType(forIdentifier: .dietaryVitaminD)!
    private lazy var healthStore = HKHealthStore()

    func refreshAuthorizationStatus() {
        guard exportEnabled, HKHealthStore.isHealthDataAvailable() else { return }
        if healthStore.authorizationStatus(for: vitaminD) != .sharingAuthorized {
            exportEnabled = false
            UserDefaults.standard.set(false, forKey: "exportSunEstimatesToHealth")
            exportStatus = "Vitamin D write permission is off in Health. Re-enable export to resume."
        }
    }

    func setExportEnabled(_ enabled: Bool) {
        exportToggleGeneration += 1
        let revision = exportToggleGeneration
        guard enabled else {
            exportEnabled = false
            UserDefaults.standard.set(false, forKey: "exportSunEstimatesToHealth")
            exportStatus = "Automatic export is off. Existing Health entries remain in Health."
            return
        }
        guard !requestingExport else { return }
        requestingExport = true
        Task {
            defer { requestingExport = false }
            do {
                guard HKHealthStore.isHealthDataAvailable() else {
                    guard revision == exportToggleGeneration else { return }
                    exportStatus = "Health is not available on this device. Sessions still save locally."
                    return
                }
                try await healthStore.requestAuthorization(toShare: [vitaminD], read: [])
                guard revision == exportToggleGeneration else { return }
                exportEnabled = healthStore.authorizationStatus(for: vitaminD) == .sharingAuthorized
                UserDefaults.standard.set(exportEnabled, forKey: "exportSunEstimatesToHealth")
                exportStatus = exportEnabled
                    ? "New saved sessions will export to Health. Use Export in session history for earlier sessions."
                    : "Vitamin D write permission was not granted. Sessions still save locally."
            } catch {
                guard revision == exportToggleGeneration else { return }
                exportStatus = "Health permission could not be requested. Sessions still save locally."
            }
        }
    }

    static func age(from components: DateComponents, now: Date = Date()) -> Int? {
        // HealthKit dateOfBirthComponents uses Gregorian; never interpret its year in a non-Gregorian device calendar.
        let calendar = components.calendar ?? Calendar(identifier: .gregorian)
        guard let date = calendar.date(from: components),
              let years = calendar.dateComponents([.year], from: date, to: now).year,
              (0...120).contains(years) else { return nil }
        return years
    }

    static func vitaminDSample(for session: ExposureSession) -> HKQuantitySample? {
        guard let end = session.end, end > session.start else { return nil }
        let amount = session.totals(until: end).iu
        guard amount.isFinite, amount > 0 else { return nil }
        return HKQuantitySample(
            type: HKQuantityType.quantityType(forIdentifier: .dietaryVitaminD)!,
            quantity: HKQuantity(unit: .gramUnit(with: .micro), doubleValue: amount * 0.025),
            start: session.start, end: end,
            metadata: [
                HKMetadataKeySyncIdentifier: "com.khouryg.fryday.sun-estimate.\(session.id.uuidString)",
                HKMetadataKeySyncVersion: 1,
                "FryDayEstimateSource": "Estimated vitamin D from sun exposure; not food or supplements",
                "FryDayModel": "Inherited, unvalidated UV exposure model",
                "FryDayOriginalValueIU": amount
            ])
    }

    func export(_ session: ExposureSession) {
        guard exportEnabled else { return }
        sessionExportFeedback[session.id] = "Exporting…"
        let previous = exportWork
        exportWork = Task {
            await previous?.value
            guard exportEnabled else {
                sessionExportFeedback[session.id] = nil
                return
            }
            guard HKHealthStore.isHealthDataAvailable(),
                  healthStore.authorizationStatus(for: vitaminD) == .sharingAuthorized else {
                exportEnabled = false
                UserDefaults.standard.set(false, forKey: "exportSunEstimatesToHealth")
                let message = "Health export permission is off. Your session is saved locally; enable permission and retry from history."
                exportStatus = message
                sessionExportFeedback[session.id] = "Permission off in Health"
                return
            }
            guard let sample = Self.vitaminDSample(for: session) else {
                exportStatus = "No positive vitamin D estimate to export. Your session remains saved locally."
                sessionExportFeedback[session.id] = "Nothing to export (0 IU)"
                return
            }
            do {
                try await healthStore.save(sample)
                exportStatus = "Session estimate exported to Health’s dietary Vitamin D category."
                sessionExportFeedback[session.id] = "Exported to Health"
            } catch {
                exportStatus = "Health export failed. Your session is saved locally; retry Export in session history."
                sessionExportFeedback[session.id] = "Export failed; saved locally"
            }
        }
    }

    // Profile import and vitamin D export request separate permissions.
    func loadProfile(completion: @escaping (Int?, SkinType?) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            lastError = "Health is not available on this device. You can set your profile manually."
            return
        }
        let birth = HKObjectType.characteristicType(forIdentifier: .dateOfBirth)!
        let skin = HKObjectType.characteristicType(forIdentifier: .fitzpatrickSkinType)!
        healthStore.requestAuthorization(toShare: [], read: [birth, skin]) { [weak self] success, error in
            Task { @MainActor in
                guard let self else { return }
                guard success else { self.lastError = error?.localizedDescription; return }
                // Read denial is intentionally indistinguishable from unavailable data.
                let age = (try? self.healthStore.dateOfBirthComponents()).flatMap { Self.age(from: $0) }
                let raw = try? self.healthStore.fitzpatrickSkinType().skinType.rawValue
                let skinType = raw.flatMap { SkinType(rawValue: $0) }
                self.lastError = age == nil && skinType == nil ? "No profile data was available. You can set your profile manually." : nil
                completion(age, skinType)
            }
        }
    }
}
