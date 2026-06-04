import SwiftUI

// MARK: - Premium Color System & Tokens
struct Theme {
    // Deep Space Background Colors
    static let darkBackground = Color(hex: "080616")
    static let darkSurface = Color(hex: "120F2D")
    static let darkCard = Color(hex: "1A163B")
    
    // Radiant Cyber Gradients
    static let backgroundGradient = LinearGradient(
        colors: [Color(hex: "0A0819"), Color(hex: "141033"), Color(hex: "080616")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Core brand accents
    static let accent = Color(hex: "6366F1") // Radiant Indigo
    static let secondaryAccent = Color(hex: "A855F7") // Cosmic Purple
    static let activeGreen = Color(hex: "10B981") // Emerald success indicator
    static let cyberCyan = Color(hex: "06B6D4") // Scanning radar cyan
    
    static let brandGradient = LinearGradient(
        colors: [Color(hex: "6366F1"), Color(hex: "A855F7")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let scanningGradient = LinearGradient(
        colors: [Color(hex: "06B6D4").opacity(0.8), Color(hex: "3B82F6").opacity(0.1)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Text weights
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.65)
    static let textMuted = Color.white.opacity(0.4)
}

// MARK: - Glassmorphic Modifiers
struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.white.opacity(0.05))
                    .background(VisualBlurHelper(style: .systemUltraThinMaterialDark))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.12), Color.white.opacity(0.02)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

// MARK: - Visual Effect Blur UIKit Bridge (for custom vibrancy & older iOS compatible blurs)
struct VisualBlurHelper: UIViewRepresentable {
    var style: UIBlurEffect.Style
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        return UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}

// MARK: - View Extension for modifiers
extension View {
    func glassCard(cornerRadius: CGFloat = 16) -> some View {
        self.modifier(GlassCardModifier(cornerRadius: cornerRadius))
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 1)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
