import SwiftUI

struct PerchHomeView: View {
    @EnvironmentObject private var store: PerchStore
    @EnvironmentObject private var purchases: PurchaseManager

    @State private var sheetMode: PlantSheetMode?
    @State private var deletingPlant: PlantEntry?
    @State private var wateredName: String?

    var body: some View {
        NavigationStack {
            ZStack {
                PCTheme.backdrop.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack {
                            Text("Perch")
                                .font(PCTheme.titleFont)
                                .foregroundStyle(PCTheme.ink)
                            Spacer()
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)

                        deskCard
                            .padding(.horizontal, 18)

                        HStack {
                            Text("Plants")
                                .font(PCTheme.headlineFont)
                                .foregroundStyle(PCTheme.ink)
                            Spacer()
                            Button {
                                if store.canAddPlant(isPro: purchases.isPro) {
                                    sheetMode = .add
                                } else {
                                    sheetMode = .paywall
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundStyle(PCTheme.moss)
                            }
                            .accessibilityIdentifier("addPlantButton")
                        }
                        .padding(.horizontal, 18)

                        if store.plants.isEmpty {
                            emptyState
                        } else {
                            VStack(spacing: 12) {
                                ForEach(store.plants) { plant in
                                    PlantRow(plant: plant) {
                                        Haptics.success()
                                        store.waterPlant(plant.id)
                                        wateredName = plant.name
                                        Task {
                                            try? await Task.sleep(nanoseconds: 1_800_000_000)
                                            if wateredName == plant.name { wateredName = nil }
                                        }
                                    } onEdit: {
                                        sheetMode = .edit(plant)
                                    } onDelete: {
                                        Haptics.warning()
                                        deletingPlant = plant
                                    }
                                }
                            }
                            .padding(.horizontal, 18)

                            if !purchases.isPro {
                                Text("Free plan: \(store.plants.count)/\(PerchStore.freePlantLimit) plants tracked")
                                    .font(.caption)
                                    .foregroundStyle(PCTheme.inkFaded)
                                    .padding(.horizontal, 18)
                            }
                        }
                    }
                    .padding(.bottom, 24)
                }

                if let name = wateredName {
                    VStack {
                        Spacer()
                        Text("\(name) watered!")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(PCTheme.moss)
                            .clipShape(Capsule())
                            .padding(.bottom, 20)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .allowsHitTesting(false)
                }
            }
            .navigationBarHidden(true)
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
            .confirmationDialog(
                "Remove \(deletingPlant?.name ?? "Plant")?",
                isPresented: Binding(
                    get: { deletingPlant != nil },
                    set: { if !$0 { deletingPlant = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Remove", role: .destructive) {
                    if let deletingPlant {
                        store.deletePlant(deletingPlant.id)
                    }
                    deletingPlant = nil
                }
                Button("Cancel", role: .cancel) { deletingPlant = nil }
            }
        }
    }

    /// The quirky signature feature: a perch bird that hops between a
    /// sitting nest and a standing branch, mirroring the desk timer's
    /// state, with its tail feathers visibly drooping the longer the
    /// current position has been held past the target interval.
    private var deskCard: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Desk Position")
                    .font(PCTheme.headlineFont)
                    .foregroundStyle(PCTheme.ink)
                Spacer()
                Text(store.position.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(store.positionDueForSwitch ? PCTheme.danger : PCTheme.clay)
                    .accessibilityIdentifier("positionLabel")
            }

            PerchBirdView(position: store.position, isDue: store.positionDueForSwitch)
                .frame(height: 90)

            Text(elapsedText)
                .font(.caption)
                .foregroundStyle(PCTheme.inkFaded)
                .accessibilityIdentifier("positionElapsedLabel")

            Button {
                store.togglePosition()
            } label: {
                Text(store.position == .sitting ? "Switch to Standing" : "Switch to Sitting")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(PCTheme.clay)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("togglePositionButton")
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(PCTheme.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(PCTheme.rule, lineWidth: 1)
        )
    }

    private var elapsedText: String {
        let mins = Int(store.positionElapsedSeconds) / 60
        let secs = Int(store.positionElapsedSeconds) % 60
        return String(format: "%d:%02d in this position", mins, secs)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "leaf")
                .font(.system(size: 34))
                .foregroundStyle(PCTheme.inkFaded)
            Text("No plants yet. Tap + to add your first one.")
                .font(.subheadline)
                .foregroundStyle(PCTheme.inkFaded)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

/// A simple flat perch-bird glyph, built from SF Symbols composited with a
/// branch/nest baseline, that visibly hops left (nest, sitting) or right
/// (branch, standing) and droops in color the longer the position has
/// overstayed its welcome.
private struct PerchBirdView: View {
    let position: DeskPosition
    let isDue: Bool

    private var birdColor: Color { isDue ? PCTheme.danger : PCTheme.clayBright }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Rectangle()
                    .fill(PCTheme.moss.opacity(0.25))
                    .frame(height: 4)
                    .offset(y: -20)

                Image(systemName: position == .sitting ? "bird.fill" : "bird")
                    .font(.system(size: 44))
                    .foregroundStyle(birdColor)
                    .offset(x: position == .sitting ? -geo.size.width / 3 : geo.size.width / 3, y: -20)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: position)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

private struct PlantRow: View {
    let plant: PlantEntry
    let onWater: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    private var statusColor: Color {
        if plant.isOverdue { return PCTheme.danger }
        if plant.thirstLevel > 0.7 { return PCTheme.clay }
        return PCTheme.moss
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(PCTheme.surfaceRaised)
                Image(systemName: "leaf.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(statusColor)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 3) {
                Text(plant.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(PCTheme.ink)
                Text(plant.isOverdue ? "Overdue for water" : "Every \(plant.wateringIntervalDays) days")
                    .font(.caption)
                    .foregroundStyle(PCTheme.inkFaded)
            }

            Spacer()

            Button(action: onWater) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(Circle().fill(PCTheme.moss))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("waterButton_\(plant.name)")

            Menu {
                Button(action: onEdit) {
                    Label("Edit Plant", systemImage: "pencil")
                }
                Button(role: .destructive, action: onDelete) {
                    Label("Remove Plant", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(PCTheme.inkFaded)
                    .padding(8)
            }
            .accessibilityIdentifier("plantMenu_\(plant.name)")
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(PCTheme.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(statusColor.opacity(0.35), lineWidth: 1.5)
        )
    }
}

#Preview {
    PerchHomeView()
        .environmentObject(PerchStore())
        .environmentObject(PurchaseManager())
}
