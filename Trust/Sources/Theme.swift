import SwiftUI
import UIKit

extension UIColor {
    convenience init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        let r, g, b, a: CGFloat
        switch s.count {
        case 8:
            r = CGFloat((v >> 24) & 0xFF) / 255
            g = CGFloat((v >> 16) & 0xFF) / 255
            b = CGFloat((v >> 8) & 0xFF) / 255
            a = CGFloat(v & 0xFF) / 255
        case 6:
            r = CGFloat((v >> 16) & 0xFF) / 255
            g = CGFloat((v >> 8) & 0xFF) / 255
            b = CGFloat(v & 0xFF) / 255
            a = 1
        default:
            r = 0
            g = 0
            b = 0
            a = 1
        }
        self.init(red: r, green: g, blue: b, alpha: a)
    }
}

extension Color {
    init(hex: String) {
        self.init(uiColor: UIColor(hex: hex))
    }

    private static func dynamic(_ light: String, _ dark: String) -> Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }

    // Brand palette (from the bundled design tokens / Lottie animations)
    static let trustBlue = Color(hex: "#0500FF")
    static let trustCyan = Color(hex: "#2D9FFF")
    static let trustMint = Color(hex: "#48FF91")
    static let trustInk = Color(hex: "#1B1B1C")

    // Dynamic theme colors
    static let appBackground = dynamic("#FFFFFF", "#0A0A0B")
    static let surface = dynamic("#F4F4F7", "#1B1B1C")
    static let surface2 = dynamic("#EAEAEF", "#2A2A2E")
    static let field = dynamic("#F4F4F7", "#1B1B1C")
    static let textPrimary = dynamic("#1B1B1C", "#FFFFFF")
    static let textSecondary = dynamic("#7C7C88", "#9C9CA8")
    static let textTertiary = dynamic("#A8A8B3", "#6E6E79")
    static let separator = dynamic("#E9E9EE", "#2C2C31")
    static let primaryButton = dynamic("#0500FF", "#4B47FF")
    static let tabAccent = dynamic("#0500FF", "#6C68FF")
    static let positive = dynamic("#0FA36B", "#48FF91")
    static let negative = dynamic("#E5484D", "#FF6B6F")
    static let positiveTint = dynamic("#E7F6EF", "#123326")
    static let negativeTint = dynamic("#FDECEC", "#3A1E20")
    static let toastBackground = dynamic("#1B1B1C", "#2C2C31")
}

enum InterWeight {
    case regular, medium, semibold
}

extension Font {
    static func inter(_ size: CGFloat, _ weight: InterWeight = .regular) -> Font {
        let name: String
        switch weight {
        case .regular: name = "Inter-Regular"
        case .medium: name = "Inter-Medium"
        case .semibold: name = "Inter-SemiBold"
        }
        return Font.custom(name, size: size)
    }
}

extension View {
    func cardStyle(_ radius: CGFloat = 16) -> some View {
        self.background(Color.surface).clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    func themed(_ app: AppState) -> some View {
        self.preferredColorScheme(app.themeMode.colorScheme)
    }
}

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct ClearBackground: UIViewControllerRepresentable {
    func makeUIViewController(context: UIViewControllerRepresentableContext<ClearBackground>) -> UIViewController {
        let vc = UIViewController()
        vc.view.backgroundColor = .clear
        return vc
    }
    func updateUIViewController(_ uiViewController: UIViewController, context: UIViewControllerRepresentableContext<ClearBackground>) {}
}
