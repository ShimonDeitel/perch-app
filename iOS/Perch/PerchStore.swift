import Foundation
import Combine
import UserNotifications

@MainActor
final class PerchStore: ObservableObject {
    @Published private(set) var plants: [PlantEntry] = []

    // Standing-desk position timer state.
    @Published private(set) var position: DeskPosition = .sitting
    @Published private(set) var positionElapsedSeconds: TimeInterval = 0
    @Published var intervalMinutes: Int = 30

    static let freePlantLimit = 3

    private let fileURL: URL
    private var timer: AnyCancellable?
    private var positionStartDate: Date = Date()

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("perch_data.json")
        if ProcessInfo.processInfo.arguments.contains("-uiTestReset") {
            try? FileManager.default.removeItem(at: fileURL)
        }
        load()
        if plants.isEmpty {
            seedDefaults()
        }
        positionStartDate = Date()
        timer = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tickPosition()
            }
    }

    private func seedDefaults() {
        plants = [
            PlantEntry(name: "Pothos", wateringIntervalDays: 7,
                       lastWateredDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!),
            PlantEntry(name: "Snake Plant", wateringIntervalDays: 14,
                       lastWateredDate: Calendar.current.date(byAdding: .day, value: -2, to: Date())!)
        ]
        save()
    }

    // MARK: - Desk position

    /// The quirky signature feature: a "perch bird" flips between a sitting
    /// nest and a standing branch, and the position timer runs continuously
    /// so switching position resets the elapsed clock and the bird visibly
    /// hops.
    func togglePosition() {
        position = (position == .sitting) ? .standing : .sitting
        positionStartDate = Date()
        positionElapsedSeconds = 0
        Haptics.medium()
    }

    private func tickPosition() {
        positionElapsedSeconds = Date().timeIntervalSince(positionStartDate)
    }

    var positionDueForSwitch: Bool {
        positionElapsedSeconds >= TimeInterval(intervalMinutes * 60)
    }

    // MARK: - Plants

    func canAddPlant(isPro: Bool) -> Bool {
        isPro || plants.count < Self.freePlantLimit
    }

    @discardableResult
    func addPlant(name: String, wateringIntervalDays: Int, isPro: Bool) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, canAddPlant(isPro: isPro) else { return false }
        plants.append(PlantEntry(name: trimmed, wateringIntervalDays: max(1, wateringIntervalDays)))
        save()
        return true
    }

    func updatePlant(_ id: UUID, name: String, wateringIntervalDays: Int) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = plants.firstIndex(where: { $0.id == id }) else { return }
        plants[idx].name = trimmed
        plants[idx].wateringIntervalDays = max(1, wateringIntervalDays)
        save()
    }

    func waterPlant(_ id: UUID) {
        guard let idx = plants.firstIndex(where: { $0.id == id }) else { return }
        plants[idx].water()
        save()
    }

    func deletePlant(_ id: UUID) {
        plants.removeAll { $0.id == id }
        save()
    }

    func movePlants(from source: IndexSet, to destination: Int) {
        plants.move(fromOffsets: source, toOffset: destination)
        save()
    }

    func deleteAllData() {
        plants = []
        seedDefaults()
    }

    var anyPlantOverdue: Bool {
        plants.contains { $0.isOverdue }
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var plants: [PlantEntry]
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            plants = decoded.plants
        }
    }

    private func save() {
        let snapshot = Snapshot(plants: plants)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
