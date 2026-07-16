import SwiftUI

/// One unified sheet enum per screen — stacking multiple `.sheet(item:)` or
/// `.alert(...)` modifiers on the same view is a known SwiftUI bug (only the
/// last-declared one reliably fires). Route every sheet through this enum.
enum PlantSheetMode: Identifiable {
    case add
    case edit(PlantEntry)
    case paywall

    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let plant): return plant.id.uuidString
        case .paywall: return "paywall"
        }
    }
}

struct PlantEditSheet: View {
    let mode: PlantSheetMode
    let onSave: (String, Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var wateringIntervalDays: Int

    init(mode: PlantSheetMode, onSave: @escaping (String, Int) -> Void) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .edit(let plant):
            _name = State(initialValue: plant.name)
            _wateringIntervalDays = State(initialValue: plant.wateringIntervalDays)
        default:
            _name = State(initialValue: "")
            _wateringIntervalDays = State(initialValue: 7)
        }
    }

    private var title: String {
        if case .edit = mode { return "Edit Plant" }
        return "New Plant"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Plant") {
                    TextField("Name (e.g. Pothos)", text: $name)
                        .accessibilityIdentifier("plantNameField")
                }
                Section("Watering") {
                    Stepper("Water every \(wateringIntervalDays) days", value: $wateringIntervalDays, in: 1...60)
                        .accessibilityIdentifier("plantIntervalStepper")
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name, wateringIntervalDays)
                        dismiss()
                    }
                    .accessibilityIdentifier("plantSaveButton")
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .dismissKeyboardOnTap()
    }
}
