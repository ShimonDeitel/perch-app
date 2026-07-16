import SwiftUI

/// Perch's identity: warm cream backdrop with a saturated clay-terracotta
/// accent and a mossy-green secondary, evoking a windowsill perch. Distinct
/// from Sprout's soil-brown/sage, and every other sibling app's palette.
enum PCTheme {
    static let backdrop = Color(red: 0.984, green: 0.965, blue: 0.925)   // warm cream
    static let surface = Color.white
    static let surfaceRaised = Color(red: 0.953, green: 0.918, blue: 0.851)
    static let ink = Color(red: 0.176, green: 0.145, blue: 0.114)
    static let inkFaded = Color(red: 0.176, green: 0.145, blue: 0.114).opacity(0.56)
    static let rule = Color.black.opacity(0.08)

    static let clay = Color(red: 0.827, green: 0.443, blue: 0.298)
    static let clayBright = Color(red: 0.898, green: 0.522, blue: 0.361)
    static let moss = Color(red: 0.396, green: 0.529, blue: 0.322)
    static let mossBright = Color(red: 0.482, green: 0.624, blue: 0.404)
    static let danger = Color(red: 0.780, green: 0.298, blue: 0.271)

    static let titleFont = Font.system(.title2, design: .rounded).weight(.bold)
    static let headlineFont = Font.system(.headline, design: .rounded).weight(.semibold)
    static let displayFont = Font.system(size: 44, weight: .bold, design: .rounded).monospacedDigit()
}

struct DismissKeyboardOnTap: ViewModifier {
    func body(content: Content) -> some View {
        content.simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil, from: nil, for: nil
                )
            }
        )
    }
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        modifier(DismissKeyboardOnTap())
    }
}

enum Haptics {
    static var enabled: Bool = true

    static func light() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
