import XCTest
@testable import Perch

final class PerchTests: XCTestCase {
    func testThirstLevelZeroRightAfterWatering() {
        let plant = PlantEntry(name: "Test", wateringIntervalDays: 7, lastWateredDate: Date())
        XCTAssertEqual(plant.thirstLevel, 0, accuracy: 0.01)
        XCTAssertFalse(plant.isOverdue)
    }

    func testThirstLevelAtHalfInterval() {
        let watered = Calendar.current.date(byAdding: .day, value: -3, to: Date())!
        // 3/6 = 0.5 for a 6-day interval; use a plant with interval 6 for a clean half.
        let plant = PlantEntry(name: "Test", wateringIntervalDays: 6, lastWateredDate: watered)
        XCTAssertEqual(plant.thirstLevel, 0.5, accuracy: 0.05)
    }

    func testIsOverdueAfterInterval() {
        let watered = Calendar.current.date(byAdding: .day, value: -10, to: Date())!
        let plant = PlantEntry(name: "Test", wateringIntervalDays: 7, lastWateredDate: watered)
        XCTAssertTrue(plant.isOverdue)
        XCTAssertEqual(plant.thirstLevel, 1.0, accuracy: 0.01)
    }

    func testWateringResetsThirst() {
        var plant = PlantEntry(name: "Test", wateringIntervalDays: 7,
                                lastWateredDate: Calendar.current.date(byAdding: .day, value: -10, to: Date())!)
        XCTAssertTrue(plant.isOverdue)
        plant.water()
        XCTAssertEqual(plant.thirstLevel, 0, accuracy: 0.01)
    }

    @MainActor
    func testStoreAddPlantRespectsFreeLimit() {
        let store = PerchStore()
        for plant in store.plants { store.deletePlant(plant.id) }
        XCTAssertTrue(store.addPlant(name: "A", wateringIntervalDays: 7, isPro: false))
        XCTAssertTrue(store.addPlant(name: "B", wateringIntervalDays: 7, isPro: false))
        XCTAssertTrue(store.addPlant(name: "C", wateringIntervalDays: 7, isPro: false))
        XCTAssertFalse(store.addPlant(name: "D", wateringIntervalDays: 7, isPro: false))
        XCTAssertTrue(store.addPlant(name: "D", wateringIntervalDays: 7, isPro: true))
    }

    @MainActor
    func testTogglePositionSwitchesAndResetsTimer() {
        let store = PerchStore()
        XCTAssertEqual(store.position, .sitting)
        store.togglePosition()
        XCTAssertEqual(store.position, .standing)
        XCTAssertEqual(store.positionElapsedSeconds, 0, accuracy: 0.5)
        store.togglePosition()
        XCTAssertEqual(store.position, .sitting)
    }

    @MainActor
    func testWaterPlantViaStoreResetsDate() {
        let store = PerchStore()
        for plant in store.plants { store.deletePlant(plant.id) }
        store.addPlant(name: "Fern", wateringIntervalDays: 7, isPro: false)
        let plant = store.plants[0]
        XCTAssertGreaterThan(plant.thirstLevel, 0)
        store.waterPlant(plant.id)
        XCTAssertEqual(store.plants[0].thirstLevel, 0, accuracy: 0.01)
    }

    @MainActor
    func testDeletePlantRemovesIt() {
        let store = PerchStore()
        for plant in store.plants { store.deletePlant(plant.id) }
        store.addPlant(name: "Removable", wateringIntervalDays: 7, isPro: false)
        let plant = store.plants[0]
        store.deletePlant(plant.id)
        XCTAssertTrue(store.plants.isEmpty)
    }
}
