import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: PerchStore
    @EnvironmentObject private var purchases: PurchaseManager
    @AppStorage("perch_haptics_enabled") private var hapticsEnabled: Bool = true

    @State private var showingDeleteConfirm = false
    @State private var sheetMode: PlantSheetMode?

    var body: some View {
        NavigationStack {
            ZStack {
                PCTheme.backdrop.ignoresSafeArea()

                Form {
                    Section {
                        if purchases.isPro {
                            HStack {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(PCTheme.clay)
                                Text("Perch Pro unlocked")
                                    .foregroundStyle(PCTheme.ink)
                            }
                        } else {
                            Button {
                                sheetMode = .paywall
                            } label: {
                                HStack {
                                    Image(systemName: "star.fill").foregroundStyle(PCTheme.clay)
                                    Text("Unlock Perch Pro")
                                        .foregroundStyle(PCTheme.ink)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(PCTheme.inkFaded)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Section("Desk Timer") {
                        Stepper("Switch every \(store.intervalMinutes) min", value: $store.intervalMinutes, in: 5...120, step: 5)
                            .accessibilityIdentifier("intervalStepper")
                    }

                    Section("Plants") {
                        ForEach(store.plants) { plant in
                            HStack {
                                Text(plant.name).foregroundStyle(PCTheme.ink)
                                Spacer()
                                Text("\(plant.wateringIntervalDays)d")
                                    .font(.caption)
                                    .foregroundStyle(PCTheme.inkFaded)
                                Button {
                                    sheetMode = .edit(plant)
                                } label: {
                                    Image(systemName: "pencil.circle").foregroundStyle(PCTheme.inkFaded)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("editPlant_\(plant.name)")
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.deletePlant(plant.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .accessibilityIdentifier("deletePlantSwipe_\(plant.name)")
                            }
                        }
                        .onMove { source, destination in
                            store.movePlants(from: source, to: destination)
                        }

                        Button {
                            if store.canAddPlant(isPro: purchases.isPro) {
                                sheetMode = .add
                            } else {
                                sheetMode = .paywall
                            }
                        } label: {
                            Label("Add Plant", systemImage: "plus.circle")
                                .foregroundStyle(PCTheme.moss)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("settingsAddPlantButton")

                        if !purchases.isPro {
                            Text("\(store.plants.count)/\(PerchStore.freePlantLimit) free plants used")
                                .font(.caption)
                                .foregroundStyle(PCTheme.inkFaded)
                        }
                    }

                    Section("Preferences") {
                        Toggle(isOn: $hapticsEnabled) {
                            Label("Haptics", systemImage: "hand.tap.fill")
                                .foregroundStyle(PCTheme.ink)
                        }
                        .tint(PCTheme.clay)
                        .onChange(of: hapticsEnabled) { _, newValue in
                            Haptics.enabled = newValue
                        }

                        Button {
                            Task { await purchases.restore() }
                        } label: {
                            Label("Restore Purchases", systemImage: "arrow.clockwise")
                                .foregroundStyle(PCTheme.ink)
                        }
                        .buttonStyle(.plain)
                    }

                    Section("About") {
                        Link(destination: URL(string: "https://shimondeitel.github.io/perch-site/privacy.html")!) {
                            Label("Privacy Policy", systemImage: "hand.raised.fill")
                                .foregroundStyle(PCTheme.ink)
                        }
                        Link(destination: URL(string: "https://shimondeitel.github.io/perch-site/support.html")!) {
                            Label("Support", systemImage: "questionmark.circle")
                                .foregroundStyle(PCTheme.ink)
                        }
                        Link(destination: URL(string: "mailto:s0533495227@gmail.com")!) {
                            Label("Contact Support", systemImage: "envelope.fill")
                                .foregroundStyle(PCTheme.ink)
                        }
                        HStack {
                            Text("Version").foregroundStyle(PCTheme.ink)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                                .foregroundStyle(PCTheme.inkFaded)
                        }
                    }

                    Section {
                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("Delete All Data", systemImage: "trash.fill")
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar { EditButton() }
            .sheet(item: $sheetMode) { mode in
                switch mode {
                case .paywall:
                    PaywallView().environmentObject(purchases)
                case .add, .edit:
                    PlantEditSheet(mode: mode) { name, interval in
                        switch mode {
                        case .add:
                            store.addPlant(name: name, wateringIntervalDays: interval, isPro: purchases.isPro)
                        case .edit(let plant):
                            store.updatePlant(plant.id, name: name, wateringIntervalDays: interval)
                        case .paywall:
                            break
                        }
                    }
                }
            }
            .alert("Delete All Data?", isPresented: $showingDeleteConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Delete Everything", role: .destructive) {
                    store.deleteAllData()
                }
            } message: {
                Text("This permanently removes every tracked plant. This cannot be undone.")
            }
        }
        .dismissKeyboardOnTap()
    }
}

#Preview {
    SettingsView()
        .environmentObject(PerchStore())
        .environmentObject(PurchaseManager())
}
