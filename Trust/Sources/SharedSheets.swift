import SwiftUI
import UIKit

// MARK: - Currency picker

struct CurrencyPickerSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    @Binding var selected: String
    @State private var search = ""

    private var results: [CurrencyOption] {
        let q = search.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty { return app.currencies }
        return app.currencies.filter { $0.code.lowercased().contains(q) || $0.name.lowercased().contains(q) }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Select Currency")
            SearchBar(text: $search, placeholder: "Search currency")
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(results) { c in
                        Button {
                            selected = c.code
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Text(c.flag).font(.system(size: 24))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(c.name)
                                        .font(.inter(15, .medium))
                                        .foregroundStyle(Color.textPrimary)
                                    Text(c.code)
                                        .font(.inter(12))
                                        .foregroundStyle(Color.textSecondary)
                                }
                                Spacer()
                                Text(c.symbol)
                                    .font(.inter(14, .medium))
                                    .foregroundStyle(Color.textSecondary)
                                if c.code == selected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(Color.primaryButton)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }
}

// MARK: - Asset picker

struct AssetPickerSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    @Binding var selected: String
    var title: String = "Select Asset"
    @State private var search = ""

    private var results: [Coin] {
        let q = search.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty { return app.coins }
        return app.coins.filter { $0.name.lowercased().contains(q) || $0.symbol.lowercased().contains(q) }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: title)
            SearchBar(text: $search, placeholder: "Search asset")
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(results) { coin in
                        Button {
                            selected = coin.symbol
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                CoinIcon(coin: coin, size: 38)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(coin.name)
                                        .font(.inter(15, .medium))
                                        .foregroundStyle(Color.textPrimary)
                                        .lineLimit(1)
                                    Text("\(coin.symbol) · \(coin.network)")
                                        .font(.inter(12))
                                        .foregroundStyle(Color.textSecondary)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 8)
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(app.priceString(coin.price))
                                        .font(.inter(14, .medium))
                                        .foregroundStyle(Color.textPrimary)
                                    if coin.holding > 0 {
                                        Text(app.cryptoAmount(coin.holding, symbol: coin.symbol))
                                            .font(.inter(12))
                                            .foregroundStyle(Color.textSecondary)
                                            .lineLimit(1)
                                    }
                                }
                                if coin.symbol == selected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(Color.primaryButton)
                                        .padding(.leading, 4)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }
}

// MARK: - Payment picker

struct PaymentPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let methods: [PaymentMethod]
    @Binding var selected: String

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: title)
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(methods) { m in
                        Button {
                            selected = m.id
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color(hex: m.tint).opacity(0.14))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: m.icon)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(Color(hex: m.tint))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(m.name)
                                        .font(.inter(15, .medium))
                                        .foregroundStyle(Color.textPrimary)
                                    Text(m.subtitle)
                                        .font(.inter(12))
                                        .foregroundStyle(Color.textSecondary)
                                }
                                Spacer(minLength: 8)
                                if let badge = m.badge {
                                    Text(badge)
                                        .font(.inter(11, .semibold))
                                        .foregroundStyle(Color.positive)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.positiveTint)
                                        .clipShape(Capsule())
                                }
                                if m.id == selected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(Color.primaryButton)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
    }
}

// MARK: - Success / processing

struct SuccessView: View {
    @EnvironmentObject var app: AppState
    let title: String
    let message: String
    var tx: Transaction? = nil
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 12)
            LottieAnim(name: "SuccessAnimation", loop: false)
                .frame(width: 200, height: 200)
            Text(title)
                .font(.inter(24, .semibold))
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.top, 2)
            Text(message)
                .font(.inter(15))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
                .padding(.horizontal, 28)
            if let tx {
                detailsCard(tx)
                    .padding(.top, 20)
                    .padding(.horizontal, 20)
            }
            Spacer(minLength: 12)
            PrimaryButton(title: "Done", action: onDone)
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground.ignoresSafeArea())
    }

    private func amountLine(_ tx: Transaction) -> String {
        switch tx.kind {
        case .buy, .receive, .swap:
            return "+\(app.formatCrypto(tx.amountCoin)) \(tx.symbol)"
        case .sell, .send:
            return "-\(app.formatCrypto(tx.amountCoin)) \(tx.symbol)"
        }
    }

    private func detailsCard(_ tx: Transaction) -> some View {
        VStack(spacing: 0) {
            detailRow("Amount", amountLine(tx), highlight: true)
            detailRow("Value", app.fiat(tx.valueUSD))
            if tx.feeUSD > 0 {
                detailRow("Network fee", app.fiat(tx.feeUSD))
            }
            detailRow("Status", tx.status, divider: false)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .cardStyle(18)
    }

    private func detailRow(_ label: String, _ value: String, highlight: Bool = false, divider: Bool = true) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(label)
                    .font(.inter(14))
                    .foregroundStyle(Color.textSecondary)
                Spacer()
                Text(value)
                    .font(.inter(14, .semibold))
                    .foregroundStyle(highlight ? Color.textPrimary : Color.textPrimary)
            }
            .padding(.vertical, 10)
            if divider {
                Rectangle().fill(Color.separator).frame(height: 1)
            }
        }
    }
}

struct ProcessingView: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            LottieAnim(name: "LoaderSpin", loop: true)
                .frame(width: 84, height: 84)
            Text(title)
                .font(.inter(18, .semibold))
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.inter(14))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 34)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground.ignoresSafeArea())
    }
}

// MARK: - Scanner

struct ScannerCorners: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let len: CGFloat = 30
        let r: CGFloat = 12
        // Top-left
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + len))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        p.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX + len, y: rect.minY))
        // Top-right
        p.move(to: CGPoint(x: rect.maxX - len, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r), control: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + len))
        // Bottom-right
        p.move(to: CGPoint(x: rect.maxX, y: rect.maxY - len))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX - len, y: rect.maxY))
        // Bottom-left
        p.move(to: CGPoint(x: rect.minX + len, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r), control: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - len))
        return p
    }
}

struct ScannerSheet: View {
    @Environment(\.dismiss) private var dismiss
    var onManual: (() -> Void)? = nil
    @State private var scan = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                ZStack {
                    Text("Scan QR Code")
                        .font(.inter(17, .semibold))
                        .foregroundStyle(Color.white)
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color.white)
                                .frame(width: 40, height: 40)
                        }
                        .buttonStyle(PressableButtonStyle())
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                }
                .frame(height: 50)
                Spacer()
                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 250, height: 250)
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.white.opacity(0.25), lineWidth: 1.5)
                        .frame(width: 250, height: 250)
                    ScannerCorners()
                        .stroke(Color.trustBlue, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 250, height: 250)
                    GeometryReader { geo in
                        Rectangle()
                            .fill(LinearGradient(colors: [Color.trustCyan.opacity(0), Color(hex: "#48FF91"), Color.trustBlue.opacity(0)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width - 34, height: 3)
                            .offset(x: 17, y: scan ? geo.size.height - 26 : 20)
                    }
                    .frame(width: 250, height: 250)
                }
                Text("Position the QR code within the frame")
                    .font(.inter(14))
                    .foregroundStyle(Color.white.opacity(0.65))
                    .padding(.top, 22)
                Spacer()
                VStack(spacing: 10) {
                    Button {
                        onManual?()
                        dismiss()
                    } label: {
                        Text("Enter address manually")
                            .font(.inter(15, .semibold))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.white.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(PressableButtonStyle())
                    Button {
                        dismiss()
                    } label: {
                        Text("Choose from Photos")
                            .font(.inter(15, .semibold))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.trustBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) {
                scan = true
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Notifications

struct NotificationsSheet: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Notifications")
            if app.unreadCount > 0 {
                HStack {
                    Spacer()
                    Button {
                        app.markAllNotificationsRead()
                    } label: {
                        Text("Mark all as read")
                            .font(.inter(13, .semibold))
                            .foregroundStyle(Color.primaryButton)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            }
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(app.notifications) { n in
                        HStack(alignment: .top, spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: n.tint).opacity(0.14))
                                    .frame(width: 38, height: 38)
                                Image(systemName: n.icon)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Color(hex: n.tint))
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(n.title)
                                        .font(.inter(15, .semibold))
                                        .foregroundStyle(Color.textPrimary)
                                    Spacer()
                                    Text(n.time)
                                        .font(.inter(12))
                                        .foregroundStyle(Color.textSecondary)
                                }
                                Text(n.body)
                                    .font(.inter(13))
                                    .foregroundStyle(Color.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            if !n.isRead {
                                Circle()
                                    .fill(Color.trustBlue)
                                    .frame(width: 7, height: 7)
                                    .padding(.top, 6)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
    }
}
