import SwiftUI

struct BuyView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    var initialSymbol: String = "BTC"

    @State private var symbol: String = ""
    @State private var input: String = ""
    @State private var paymentId: String = "card"
    @State private var showCurrency = false
    @State private var showAsset = false
    @State private var showPayment = false
    @State private var showInfo = false
    @State private var successTx: Transaction?

    private let presets: [Double] = [50, 100, 250, 500]

    var body: some View {
        Group {
            if let coin = app.coin(symbol) {
                content(coin)
            } else {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Loading market…")
                        .font(.inter(14))
                        .foregroundStyle(Color.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.appBackground.ignoresSafeArea())
            }
        }
        .onAppear {
            if symbol.isEmpty {
                symbol = app.coin(initialSymbol) != nil ? initialSymbol : (app.coins.first?.symbol ?? "BTC")
            }
        }
        .onChange(of: app.currencyCode) { _, _ in
            input = ""
        }
        .sheet(isPresented: $showCurrency) {
            CurrencyPickerSheet(selected: $app.currencyCode)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .sheet(isPresented: $showAsset) {
            AssetPickerSheet(selected: $symbol, title: "Select Asset")
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .sheet(isPresented: $showPayment) {
            PaymentPickerSheet(title: "Select Payment Method", methods: app.paymentMethods, selected: $paymentId)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .alert("Demo pricing", isPresented: $showInfo) {
            Button("Got it", role: .cancel) {}
        } message: {
            Text("This is a UI recreation. Coin prices and currency rates are fixed mock values, and no real purchase or payment takes place.")
        }
        .fullScreenCover(item: $successTx) { tx in
            SuccessView(
                title: "Purchase Complete",
                message: "You bought \(app.formatCrypto(tx.amountCoin)) \(tx.symbol).\n\nThis is a mock purchase — no real payment was made.",
                tx: tx,
                onDone: {
                    successTx = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        dismiss()
                    }
                }
            )
            .themed(app)
        }
    }

    // MARK: - Derived values

    private var localAmount: Double {
        Double(input) ?? 0
    }

    private var displayAmount: String {
        let c = app.currency
        let body = input.isEmpty ? "0" : input
        return c.symbolAfter ? "\(body) \(c.symbol)" : "\(c.symbol)\(body)"
    }

    // MARK: - Content

    @ViewBuilder
    private func content(_ coin: Coin) -> some View {
        let usd = app.toUSD(localAmount)
        let qty = coin.price > 0 ? usd / coin.price : 0
        let method = app.payment(paymentId)

        VStack(spacing: 0) {
            BackHeader(title: "Buy \(coin.symbol)")

            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Button {
                        showCurrency = true
                    } label: {
                        HStack(spacing: 6) {
                            Text(app.currency.flag).font(.system(size: 16))
                            Text(app.currency.code)
                                .font(.inter(13, .semibold))
                                .foregroundStyle(Color.textPrimary)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Color.textSecondary)
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 34)
                        .background(Color.surface)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(PressableButtonStyle())

                    Button {
                        showInfo = true
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Color.textSecondary)
                            .frame(width: 34, height: 34)
                    }
                    .buttonStyle(PressableButtonStyle())

                    Spacer()

                    Text("Mock purchase")
                        .font(.inter(11, .semibold))
                        .foregroundStyle(Color.textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.surface)
                        .clipShape(Capsule())
                }

                // Asset selector
                Button {
                    showAsset = true
                } label: {
                    HStack(spacing: 10) {
                        CoinIcon(coin: coin, size: 34)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(coin.name)
                                .font(.inter(15, .semibold))
                                .foregroundStyle(Color.textPrimary)
                                .lineLimit(1)
                            Text("\(coin.symbol) · \(coin.network)")
                                .font(.inter(12))
                                .foregroundStyle(Color.textSecondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 6)
                        VStack(alignment: .trailing, spacing: 1) {
                            Text(app.priceString(coin.price))
                                .font(.inter(13, .semibold))
                                .foregroundStyle(Color.textPrimary)
                                .lineLimit(1)
                            Text(app.percentString(coin.change24h))
                                .font(.inter(11, .medium))
                                .foregroundStyle(coin.change24h >= 0 ? Color.positive : Color.negative)
                        }
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Color.textTertiary)
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 56)
                    .cardStyle(16)
                }
                .buttonStyle(PressableButtonStyle())

                // Promo banner
                HStack(spacing: 8) {
                    Image(systemName: "tag.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.trustBlue)
                    Text("Reduced fees for holding 100+ TWT.")
                        .font(.inter(12, .medium))
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text("Learn more")
                        .font(.inter(12, .semibold))
                        .foregroundStyle(Color.primaryButton)
                }
                .padding(.horizontal, 12)
                .frame(height: 40)
                .background(Color.trustBlue.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                // Big amount
                Text(displayAmount)
                    .font(.inter(54, .semibold))
                    .foregroundStyle(input.isEmpty ? Color.textTertiary : Color.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                    .padding(.bottom, 2)

                HStack(spacing: 6) {
                    Text("≈ \(app.formatCrypto(qty)) \(coin.symbol)")
                        .font(.inter(15, .medium))
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.textSecondary)
                }
                .frame(maxWidth: .infinity)

                if localAmount > 0 {
                    Text("1 \(coin.symbol) ≈ \(app.priceString(coin.price))")
                        .font(.inter(12))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 6)

                // Payment method row
                Button {
                    showPayment = true
                } label: {
                    HStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(Color(hex: method.tint).opacity(0.14))
                                .frame(width: 34, height: 34)
                            Image(systemName: method.icon)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color(hex: method.tint))
                        }
                        VStack(alignment: .leading, spacing: 1) {
                            Text(method.name)
                                .font(.inter(14, .semibold))
                                .foregroundStyle(Color.textPrimary)
                                .lineLimit(1)
                            Text(method.subtitle)
                                .font(.inter(12))
                                .foregroundStyle(Color.textSecondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 6)
                        if let badge = method.badge {
                            Text(badge)
                                .font(.inter(10, .semibold))
                                .foregroundStyle(Color.positive)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Color.positiveTint)
                                .clipShape(Capsule())
                        }
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Color.textTertiary)
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 54)
                    .cardStyle(16)
                }
                .buttonStyle(PressableButtonStyle())

                // Preset amounts
                HStack(spacing: 8) {
                    ForEach(presets, id: \.self) { value in
                        Button {
                            input = presetInput(value)
                        } label: {
                            Text(app.shortFiat(value))
                                .font(.inter(13, .semibold))
                                .foregroundStyle(Color.textPrimary)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity)
                                .frame(height: 34)
                                .background(Color.surface)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }

                PrimaryButton(title: localAmount > 0 ? "Continue" : "Enter an amount", enabled: localAmount > 0) {
                    buy(coin)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 2)

            KeypadView(onKey: handleKey)
                .padding(.top, 6)
                .padding(.bottom, 4)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    // MARK: - Input handling

    private func presetInput(_ usd: Double) -> String {
        let local = usd * app.currency.rate
        let d = app.currency.decimals
        if d == 0 { return String(format: "%.0f", local) }
        return String(format: "%.\(d)f", local)
    }

    private func handleKey(_ key: String) {
        let maxDecimals = app.currency.decimals
        switch key {
        case "back":
            if !input.isEmpty { input.removeLast() }
        case ".":
            guard maxDecimals > 0, !input.contains(".") else { return }
            input = input.isEmpty ? "0." : input + "."
        default:
            // digit
            if let dotIndex = input.firstIndex(of: ".") {
                let decimals = input.distance(from: input.index(after: dotIndex), to: input.endIndex)
                if decimals >= maxDecimals { return }
            }
            let digitCount = input.filter { $0 != "." }.count
            if digitCount >= 9 { return }
            if input == "0" {
                input = key
            } else {
                input += key
            }
        }
    }

    private func buy(_ coin: Coin) {
        let local = Double(input) ?? 0
        guard local > 0 else { return }
        if let tx = app.buy(symbol: coin.symbol, spendLocal: local, paymentId: paymentId) {
            input = ""
            successTx = tx
        }
    }
}
