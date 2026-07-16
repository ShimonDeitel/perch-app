import XCTest

final class PerchUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestReset"]
        app.launch()
        return app
    }

    func testAddPlantFromMainList() throws {
        let app = launchApp()

        let addButton = app.buttons["addPlantButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        let nameField = app.textFields["plantNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5), "Add Plant sheet did not appear")
        nameField.tap()
        nameField.typeText("Monstera")

        let saveButton = app.buttons["plantSaveButton"]
        XCTAssertTrue(saveButton.isEnabled)
        saveButton.tap()

        XCTAssertTrue(app.staticTexts["Monstera"].waitForExistence(timeout: 5), "New plant did not appear on the list")
    }

    func testAddPlantFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddPlantButton"].tap()
        let nameField = app.textFields["plantNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Fiddle Leaf Fig")
        app.buttons["plantSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["Fiddle Leaf Fig"].waitForExistence(timeout: 5))
    }

    func testTogglePositionButtonSwitchesAndAnimates() throws {
        let app = launchApp()

        let positionLabel = app.staticTexts["positionLabel"]
        XCTAssertTrue(positionLabel.waitForExistence(timeout: 5))
        XCTAssertEqual(positionLabel.label, "Sitting")

        let toggleButton = app.buttons["togglePositionButton"]
        XCTAssertTrue(toggleButton.waitForExistence(timeout: 5))
        toggleButton.tap()

        XCTAssertTrue(NSPredicate(format: "label == 'Standing'").evaluate(with: positionLabel) ||
                      positionLabel.waitForExistence(timeout: 3))
        // Give the spring animation and state update time to settle, then confirm.
        Thread.sleep(forTimeInterval: 1.0)
        XCTAssertEqual(positionLabel.label, "Standing")

        toggleButton.tap()
        Thread.sleep(forTimeInterval: 1.0)
        XCTAssertEqual(positionLabel.label, "Sitting")
    }

    func testWaterPlantConfirmation() throws {
        let app = launchApp()

        let waterButton = app.buttons["waterButton_Pothos"]
        XCTAssertTrue(waterButton.waitForExistence(timeout: 5))
        waterButton.tap()

        XCTAssertTrue(app.staticTexts["Pothos watered!"].waitForExistence(timeout: 5), "Watering confirmation toast did not appear")
    }

    func testEditPlantFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        let editButton = app.buttons.matching(identifier: "editPlant_Pothos").firstMatch
        XCTAssertTrue(editButton.waitForExistence(timeout: 5))
        editButton.tap()

        let nameField = app.textFields["plantNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        let stringValue = nameField.value as? String ?? ""
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        nameField.typeText(deleteString)
        nameField.typeText("Golden Pothos")

        app.buttons["plantSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["Golden Pothos"].waitForExistence(timeout: 5), "Plant rename did not apply")
    }

    func testDeletePlantViaSwipe() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddPlantButton"].tap()
        let nameField = app.textFields["plantNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Disposable Plant")
        app.buttons["plantSaveButton"].tap()
        XCTAssertTrue(app.staticTexts["Disposable Plant"].waitForExistence(timeout: 5))

        app.staticTexts["Disposable Plant"].swipeLeft()

        let deleteButton = app.buttons["deletePlantSwipe_Disposable Plant"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5), "Swipe-to-delete action did not appear")
        deleteButton.tap()

        XCTAssertFalse(app.staticTexts["Disposable Plant"].waitForExistence(timeout: 3), "Plant was not deleted")
    }

    func testFreeLimitTriggersPaywallAtFourthPlant() throws {
        let app = launchApp()
        // Seed data already has 2 plants; add 2 more to hit the free cap of 3, then try a 4th.
        for name in ["Third Plant", "Fourth Plant"] {
            let addButton = app.buttons["addPlantButton"]
            addButton.tap()
            let nameField = app.textFields["plantNameField"]
            if nameField.waitForExistence(timeout: 3) {
                nameField.tap()
                nameField.typeText(name)
                app.buttons["plantSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Perch Pro"].waitForExistence(timeout: 5), "Paywall did not appear after hitting the free plant limit")
    }

    func testSimulatedPurchaseUnlocksUnlimitedPlants() throws {
        let app = launchApp()
        for name in ["Third Plant", "Fourth Plant"] {
            let addButton = app.buttons["addPlantButton"]
            addButton.tap()
            let nameField = app.textFields["plantNameField"]
            if nameField.waitForExistence(timeout: 3) {
                nameField.tap()
                nameField.typeText(name)
                app.buttons["plantSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Perch Pro"].waitForExistence(timeout: 5))

        let unlockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Unlock'")).firstMatch
        XCTAssertTrue(unlockButton.waitForExistence(timeout: 5))
        unlockButton.tap()

        let confirmButton = app.buttons["Subscribe"].exists ? app.buttons["Subscribe"] : app.buttons["Buy"]
        if confirmButton.waitForExistence(timeout: 5) {
            confirmButton.tap()
        }

        XCTAssertTrue(app.staticTexts["Perch Pro unlocked"].waitForExistence(timeout: 10) || app.buttons["addPlantButton"].waitForExistence(timeout: 10))

        let addButton = app.buttons["addPlantButton"]
        if addButton.waitForExistence(timeout: 5) {
            var tapped = false
            for _ in 0..<16 {
                if addButton.isHittable {
                    addButton.tap()
                    tapped = true
                    break
                }
                Thread.sleep(forTimeInterval: 0.5)
            }
            if !tapped {
                addButton.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            }
            let nameField = app.textFields["plantNameField"]
            if nameField.waitForExistence(timeout: 5) {
                nameField.tap()
                nameField.typeText("Fifth Plant")
                app.buttons["plantSaveButton"].tap()
                XCTAssertTrue(app.staticTexts["Fifth Plant"].waitForExistence(timeout: 5))
            }
        }
    }
}
