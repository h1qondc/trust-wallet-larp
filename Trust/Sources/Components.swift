import SwiftUI

// MARK: - Header

struct HeaderBar: View {
    let title: String
    var leadingIcon: String? = nil
    var leadingAction: (() -> Void)? = nil
    var trailing: AnyView? = nil

    var body: some View {
        ZStack {
            Text(title)
                .font(.inter(17, .semibold))
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
            HStack {
                if let leadingIcon, let leadingAction {
                    Button(action: leadingAction) {
                        Image(systemName: leadingIcon)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Color.textPrimary)
                            .frame(width: 40, height: 40, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                Spacer()
                if let trailing {
                    trailing
                }
            }
        }
        .frame(height: 46)
        .padding(.horizontal, 16)
    }
}

struct BackHeader: View {
    let title: String
    var onBack: (() -> Void)? = nil
    var trailing: AnyView? = nil
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HeaderBar(title: title, leadingIcon: "chevron.left", leadingAction: {
            if let onBack { onBack() } else { dismiss() }
        }, trailing: trailing)
    }
}

struct SheetHeader: View {
    let title: String
    var onClose: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 8) {
            Capsule()
                .fill(Color.textTertiary.opacity(0.45))
                .frame(width: 38, height: 5)
                .padding(.top, 8)
            ZStack {
                Text(title)
                    .font(.inter(17, .semibold))
                    .foregroundStyle(Color.textPrimary)
                HStack {
                    Spacer()
                    Button {
                        if let onClose { onClose() } else { dismiss() }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.textSecondary)
                            .frame(width: 30, height: 30)
                            .background(Color.surface)
                            .clipShape(Circle())
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 6)
        }
    }
}

// MARK: - Buttons

struct PrimaryButton: View {
    let title: String
    var enabled: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.inter(16, .semibold))
                .foregroundStyle(enabled ? Color.white : Color.textSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(enabled ? Color.primaryButton : Color.surface2)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!enabled)
    }
}

struct SecondaryButton: View {
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.inter(16, .semibold))
                .foregroundStyle(Color.textPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color.surface)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
    }
}

struct IconButton: View {
    let icon: String
    var tint: Color = Color.textPrimary
    var size: CGFloat = 40
    var bg: Color? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: size, height: size)
                .background(bg ?? Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
    }
}

// MARK: - Inputs

struct SearchBar: View {
    @Binding var text: String
    var placeholder: String = "Search"

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color.textSecondary)
            TextField(placeholder, text: $text)
                .font(.inter(15))
                .foregroundStyle(Color.textPrimary)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(Color.textTertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct KeypadView: View {
    var showDecimal: Bool = true
    let onKey: (String) -> Void

    private var rows: [[String]] {
        [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], [showDecimal ? "." : "", "0", "back"]]
    }

    var body: some View {
        VStack(spacing: 2) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(row, id: \.self) { key in
                        if key.isEmpty {
                            Color.clear.frame(maxWidth: .infinity).frame(height: 54)
                        } else {
                            Button {
                                onKey(key)
                            } label: {
                                Group {
                                    if key == "back" {
                                        Image(systemName: "delete.left")
                                            .font(.system(size: 21, weight: .regular))
                                    } else {
                                        Text(key)
                                            .font(.inter(25, .medium))
                                    }
                                }
                                .foregroundStyle(Color.textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 10)
    }
}

// MARK: - Coin / rows

struct CoinIcon: View {
    let coin: Coin
    var size: CGFloat = 40

    var body: some View {
        Image(coin.logoName)
            .resizable()
            .interpolation(.high)
            .aspectRatio(contentMode: .fill)
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(Circle().stroke(Color.primary.opacity(0.06), lineWidth: 0.5))
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle().fill(Color.surface).frame(width: 54, height: 54)
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(Color.textPrimary)
                }
                Text(title)
                    .font(.inter(12, .medium))
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

struct ChangePill: View {
    let change: Double
    var compact: Bool = true

    var body: some View {
        let up = change >= 0
        HStack(spacing: 3) {
            Image(systemName: up ? "arrow.up.right" : "arrow.down.right")
                .font(.system(size: compact ? 9 : 11, weight: .bold))
            Text(String(format: "%.2f%%", abs(change)))
                .font(.inter(compact ? 12 : 13, .semibold))
        }
        .foregroundStyle(up ? Color.positive : Color.negative)
        .padding(.horizontal, compact ? 7 : 10)
        .padding(.vertical, compact ? 4 : 6)
        .background(up ? Color.positiveTint : Color.negativeTint)
        .clipShape(Capsule())
    }
}

struct NetworkTag: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.inter(11, .medium))
            .foregroundStyle(Color.textSecondary)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.surface2)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

struct CoinListRow: View {
    @EnvironmentObject var app: AppState
    let coin: Coin
    var showHolding: Bool = true
    var searchMode: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            CoinIcon(coin: coin, size: 40)
            VStack(alignment: .leading, spacing: 3) {
                Text(coin.name)
                    .font(.inter(15, .medium))
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                if searchMode {
                    Text("\(coin.symbol) · \(coin.network)")
                        .font(.inter(13))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                } else if showHolding {
                    Text(app.cryptoAmount(coin.holding, symbol: coin.symbol))
                        .font(.inter(13))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                } else {
                    Text(app.priceString(coin.price))
                        .font(.inter(13))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 3) {
                Text(searchMode ? app.priceString(coin.price) : app.fiat(coin.valueUSD, hideable: true))
                    .font(.inter(15, .semibold))
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                Text(app.percentString(coin.change24h))
                    .font(.inter(12, .medium))
                    .foregroundStyle(coin.change24h >= 0 ? Color.positive : Color.negative)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }
}

struct TxRow: View {
    @EnvironmentObject var app: AppState
    let tx: Transaction

    private var iconBg: Color {
        switch tx.kind {
        case .buy: return Color.trustBlue.opacity(0.12)
        case .sell: return Color(hex: "#F59E0B").opacity(0.16)
        case .send: return Color.negative.opacity(0.12)
        case .receive: return Color.positive.opacity(0.14)
        case .swap: return Color.trustCyan.opacity(0.16)
        }
    }

    private var iconColor: Color {
        switch tx.kind {
        case .buy: return Color.primaryButton
        case .sell: return Color(hex: "#D97706")
        case .send: return Color.negative
        case .receive: return Color.positive
        case .swap: return Color.trustCyan
        }
    }

    private var amountText: String {
        let prefix: String
        switch tx.kind {
        case .buy, .receive: prefix = "+"
        case .sell, .send: prefix = "-"
        case .swap: prefix = "+"
        }
        return "\(prefix)\(app.formatCrypto(tx.amountCoin)) \(tx.symbol)"
    }

    private var amountColor: Color {
        switch tx.kind {
        case .buy, .receive, .swap: return Color.positive
        case .sell, .send: return Color.textPrimary
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(iconBg).frame(width: 40, height: 40)
                Image(systemName: tx.kind.icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(iconColor)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(tx.title)
                    .font(.inter(15, .medium))
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                Text(app.dateString(tx.date))
                    .font(.inter(12))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 3) {
                Text(amountText)
                    .font(.inter(14, .semibold))
                    .foregroundStyle(amountColor)
                    .lineLimit(1)
                Text(app.fiat(tx.valueUSD))
                    .font(.inter(12))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

// MARK: - Toast / empty

struct ToastOverlay: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        Group {
            if let toast = app.toast {
                Text(toast.text)
                    .font(.inter(14, .medium))
                    .foregroundStyle(Color.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(Color.toastBackground.opacity(0.96))
                    .clipShape(Capsule())
                    .shadow(color: Color.black.opacity(0.18), radius: 12, y: 4)
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.82), value: app.toast)
    }
}

struct EmptyStateView: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 10) {
            LottieAnim(name: "EmptyWallet", loop: true)
                .frame(width: 150, height: 150)
            Text(title)
                .font(.inter(17, .semibold))
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.inter(14))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 28)
        .frame(maxWidth: .infinity)
    }
}

struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.inter(13, .semibold))
            .foregroundStyle(Color.textSecondary)
            .textCase(.uppercase)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    var detail: String? = nil
    var tint: Color = Color.textPrimary
    var showChevron: Bool = true
    var showDivider: Bool = true

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.surface2)
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(tint)
                }
                Text(title)
                    .font(.inter(15, .medium))
                    .foregroundStyle(Color.textPrimary)
                Spacer(minLength: 8)
                if let detail {
                    Text(detail)
                        .font(.inter(14))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                }
                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.textTertiary)
                }
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 54)
            if showDivider {
                Rectangle()
                    .fill(Color.separator)
                    .frame(height: 1)
                    .padding(.leading, 58)
            }
        }
        .contentShape(Rectangle())
    }
}

extension View {
    func screenBackground() -> some View {
        self.background(Color.appBackground.ignoresSafeArea())
    }
}
