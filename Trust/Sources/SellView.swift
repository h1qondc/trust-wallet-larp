import SwiftUI

struct SellView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    var initialSymbol: String = "BTC"

    @State private var symbol: String = ""
    @State private var input: String = ""
    @State private var payoutId: String = "bank"
    @State private var showAsset = false
    @State private var showPayout = false
    @State private var successTx: Transaction?

    var body: some View {
        Group {
            if let coin = app.coin(symbol) {
                content(coin)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.appBackground.ignoresSafeArea())
            }
        }
        .onAppear {
            if symbol.isEmpty {
                if app.coin(initialSymbol) != nil {
                    symbol = initialSymbol
                } else {
                    symbol = app.portfolio.first?.symbol ?? app.coins.first?.symbol ?? "BTC"
                }
            }
        }
        .sheet(isPresented: $showAsset) {
            AssetPickerSheet(selected: $symbol, title: "Select Asset")
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .sheet(isPresented: $showPayout) {
            PaymentPickerSheet(title: "Select Payout Method", methods: app.payoutMethods, selected: $payoutId)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .fullScreenCover(item: $successTx) { tx in
            SuccessView(
                title: "Sale Complete",
                message: "You sold \(app.formatCrypto(tx.amountCoin)) \(tx.symbol) for \(app.fiat(tx.valueUSD)).\n\nThis is a mock sale — no real payout was made.",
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

    private var qty: Double {
        Double(input) ?? 0
    }

    private var displayAmount: String {
        let body = input.isEmpty ? "0" : input
        return "\(body) \(symbol)"
    }

    @ViewBuilder
    private func content(_ coin: Coin) -> some View {
        let usd = qty * coin.price
        let payout = app.payout(payoutId)
        let tooMuch = qty > coin.holding + 0.00000001
        let valid = qty > 0 && !tooMuch

        VStack(spacing: 0) {
            BackHeader(title: "Sell \(coin.symbol)")

            VStack(spacing: 8) {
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

                HStack {
                    Text("Available: \(app.cryptoAmount(coin.holding, symbol: coin.symbol))")
                        .font(.inter(12, .medium))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                    Spacer(minLength: 6)
                    Button {
                        input = maxInput(coin.holding)
                    } label: {
                        Text("Max")
                            .font(.inter(12, .semibold))
                            .foregroundStyle(Color.primaryButton)
                            .padding(.horizontal, 12)
                            .frame(height: 28)
                            .background(Color.trustBlue.opacity(0.08))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.horizontal, 2)

                // Amount
                Text(displayAmount)
                    .font(.inter(46, .semibold))
                    .foregroundStyle(input.isEmpty ? Color.textTertiary : Color.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 6)

                Text("≈ \(app.fiat(usd))")
                    .font(.inter(15, .medium))
                    .foregroundStyle(tooMuch ? Color.negative : Color.textSecondary)
                    .lineLimit(1)

                if tooMuch {
                    Text("Insufficient balance")
                        .font(.inter(12, .semibold))
                        .foregroundStyle(Color.negative)
                }

                Spacer(minLength: 6)

                // Payout method
                Button {
                    showPayout = true
                } label: {
                    HStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(Color(hex: payout.tint).opacity(0.14))
                                .frame(width: 34, height: 34)
                            Image(systemName: payout.icon)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color(hex: payout.tint))
                        }
                        VStack(alignment: .leading, spacing: 1) {
                            Text(payout.name)
                                .font(.inter(14, .semibold))
                                .foregroundStyle(Color.textPrimary)
                                .lineLimit(1)
                            Text(payout.subtitle)
                                .font(.inter(12))
                                .foregroundStyle(Color.textSecondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 6)
                        if let badge = payout.badge {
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

                PrimaryButton(title: valid ? "Continue" : (tooMuch ? "Insufficient balance" : "Enter an amount"), enabled: valid) {
                    sell(coin)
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

    private func maxInput(_ holding: Double) -> String {
        // round down to 8 decimals so the value can never exceed the balance
        var s = String(format: "%.8f", max(0, holding))
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        return s
    }

    private func handleKey(_ key: String) {
        switch key {
        case "back":
            if !input.isEmpty { input.removeLast() }
        case ".":
            guard !input.contains(".") else { return }
            input = input.isEmpty ? "0." : input + "."
        default:
            if let dotIndex = input.firstIndex(of: ".") {
                let decimals = input.distance(from: input.index(after: dotIndex), to: input.endIndex)
                if decimals >= 8 { return }
            }
            let digits = input.filter { $0 != "." }.count
            if digits >= 9 { return }
            if input == "0" {
                input = key
            } else {
                input += key
            }
        }
    }

    private func sell(_ coin: Coin) {
        let amount = Double(input) ?? 0
        guard amount > 0, amount <= coin.holding + 0.00000001 else { return }
        let usd = amount * coin.price
        let local = usd * app.currency.rate
        if let tx = app.sell(symbol: coin.symbol, receiveLocal: local, methodId: payoutId) {
            input = ""
            successTx = tx
        }
    }
}
