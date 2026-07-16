import Foundation

enum DeskPosition: String, Codable {
    case sitting = "Sitting"
    case standing = "Standing"

    var symbolName: String {
        switch self {
        case .sitting: return "chair.fill"
        case .standing: return "figure.stand"
        }
    }
}

struct PlantEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var wateringIntervalDays: Int
    var lastWateredDate: Date
    var createdDate: Date

    init(
        id: UUID = UUID(),
        name: String,
        wateringIntervalDays: Int = 7,
        lastWateredDate: Date = Date(),
        createdDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.wateringIntervalDays = wateringIntervalDays
        self.lastWateredDate = lastWateredDate
        self.createdDate = createdDate
    }

    var daysSinceWatered: Double {
        Date().timeIntervalSince(lastWateredDate) / 86400.0
    }

    /// 0 = just watered, 1 = fully due (or overdue).
    var thirstLevel: Double {
        guard wateringIntervalDays > 0 else { return 1 }
        return min(1, max(0, daysSinceWatered / Double(wateringIntervalDays)))
    }

    var isOverdue: Bool { daysSinceWatered > Double(wateringIntervalDays) }

    mutating func water(now: Date = Date()) {
        lastWateredDate = now
    }
}
