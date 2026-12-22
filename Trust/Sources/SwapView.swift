import SwiftUI

struct SwapView: View {
    @EnvironmentObject var app: AppState
    @State private var paySymbol = "BTC"
    @State private var getSymbol = "USDT"
    @State private var payText = ""
    @State private var showPayPicker = false
    @State private var showGetPicker = false
    @State private var showConfirm = false
    @State private var showInfo = false
    @State private var errorMessage: String?
    @State private var successTx: Transaction?

    private var payCoin: Coin? {
        app.coin(paySymbol) ?? app.coins.first
    }

    private var getCoin: Coin? {
        app.coin(getSymbol) ?? app.coins.first
    }

    private var payAmount: Double {
        Double(payText) ?? 0
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HeaderBar(
                    title: "Swap",
                    trailing: AnyView(
                        Button {
                            showInfo = true
                        } label: {
                            Image(systemName: "info.circle")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundStyle(Color.textPrimary)
                                .frame(width: 40, height: 40)
                        }
                        .buttonStyle(PressableButtonStyle())
                    )
                )
                ScrollView(showsIndicators: false) {
                    if let pay = payCoin, let get = getCoin {
                        content(pay, get)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear { ensureSelections() }
        .onChange(of: app.coins.count) { _, _ in ensureSelections() }
        .sheet(isPresented: $showPayPicker) {
            AssetPickerSheet(selected: $paySymbol, title: "Select Pay Asset")
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .sheet(isPresented: $showGetPicker) {
            AssetPickerSheet(selected: $getSymbol, title: "Select Get Asset")
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .alert("Confirm Swap", isPresented: $showConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Swap") { performSwap() }
        } message: {
            if let pay = payCoin, let get = getCoin {
                let receive = receiveAmount(pay, get)
                Text("Swap \(app.formatCrypto(payAmount)) \(pay.symbol) for ≈ \(app.formatCrypto(receive)) \(get.symbol)?\n\nMock swap at fixed demo rates.")
            }
        }
        .alert("Cannot Swap", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
        .alert("Demo swap", isPresented: $showInfo) {
            Button("Got it", role: .cancel) {}
        } message: {
            Text("Swaps use fixed mock prices with no fees or slippage. No real exchange or blockchain transaction takes place.")
        }
        .fullScreenCover(item: $successTx) { tx in
            SuccessView(
                title: "Swap Complete",
                message: "\(tx.note).\n\nThis is a demo swap — no real exchange happened.",
                tx: tx,
                onDone: {
                    successTx = nil
                    payText = ""
                }
            )
            .themed(app)
        }
    }

    private func ensureSelections() {
        if app.coin(paySymbol) == nil {
            paySymbol = app.coins.first?.symbol ?? "BTC"
        }
        if app.coin(getSymbol) == nil || getSymbol == paySymbol {
            getSymbol = app.coins.first(where: { $0.symbol != paySymbol })?.symbol ?? "USDT"
        }
    }

    private func receiveAmount(_ pay: Coin, _ get: Coin) -> Double {
        guard pay.price > 0 else { return 0 }
        return payAmount * pay.price / get.price
    }

    private func handlePayChange(_ newValue: String) {
        let filtered = newValue.filter { "0123456789.".contains($0) }
        var seenDot = false
        var cleaned = ""
        for ch in filtered {
            if ch == "." {
                if seenDot { continue }
                seenDot = true
            }
            cleaned.append(ch)
        }
        if let dotIndex = cleaned.firstIndex(of: ".") {
            let decimals = cleaned.distance(from: cleaned.index(after: dotIndex), to: cleaned.endIndex)
            if decimals > 8 {
                cleaned = String(cleaned.prefix(cleaned.count - (decimals - 8)))
            }
        }
        if cleaned != newValue {
            payText = cleaned
        }
    }

    @ViewBuilder
    private func content(_ pay: Coin, _ get: Coin) -> some View {
        let receive = receiveAmount(pay, get)
        let usd = payAmount * pay.price
        let tooMuch = payAmount > pay.holding + 0.00000001
        let valid = payAmount > 0 && !tooMuch && pay.symbol != get.symbol

        VStack(spacing: 10) {
            // You Pay
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("You Pay")
                        .font(.inter(13, .semibold))
                        .foregroundStyle(Color.textSecondary)
                    Spacer()
                    Text("Available: \(app.formatCrypto(pay.holding)) \(pay.symbol)")
                        .font(.inter(11, .medium))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                    Button {
                        var s = String(format: "%.8f", max(0, pay.holding))
                        while s.hasSuffix("0") { s.removeLast() }
                        if s.hasSuffix(".") { s.removeLast() }
                        payText = s
                    } label: {
                        Text("Max")
                            .font(.inter(11, .semibold))
                            .foregroundStyle(Color.primaryButton)
                    }
                    .buttonStyle(.plain)
                }
                HStack(spacing: 8) {
                    TextField("0", text: Binding(
                        get: { payText },
                        set: { handlePayChange($0) }
                    ))
                    .font(.inter(30, .semibold))
                    .foregroundStyle(tooMuch ? Color.negative : Color.textPrimary)
                    .keyboardType(.decimalPad)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)

                    Button {
                        showPayPicker = true
                    } label: {
                        coinChip(pay)
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                HStack {
                    Text(payAmount > 0 ? "≈ \(app.fiat(usd))" : "Enter an amount")
                        .font(.inter(12, .medium))
                        .foregroundStyle(tooMuch ? Color.negative : Color.textTertiary)
                    Spacer()
                    if tooMuch {
                        Text("Insufficient balance")
                            .font(.inter(12, .semibold))
                            .foregroundStyle(Color.negative)
                    }
                }
            }
            .padding(16)
            .cardStyle(20)

            // Switch button
            ZStack {
                Circle()
                    .fill(Color.surface2)
                    .frame(width: 42, height: 42)
                Circle()
                    .stroke(Color.appBackground, lineWidth: 4)
                    .frame(width: 42, height: 42)
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                        let oldPay = paySymbol
                        paySymbol = getSymbol
                        getSymbol = oldPay
                        payText = ""
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.textPrimary)
                        .frame(width: 42, height: 42)
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(.vertical, -18)
            .zIndex(2)

            // You Get
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("You Get")
                        .font(.inter(13, .semibold))
                        .foregroundStyle(Color.textSecondary)
                    Spacer()
                    if pay.symbol == get.symbol {
                        Text("Choose a different asset")
                            .font(.inter(11, .semibold))
                            .foregroundStyle(Color.negative)
                    } else {
                        Text("Balance: \(app.formatCrypto(get.holding)) \(get.symbol)")
                            .font(.inter(11, .medium))
                            .foregroundStyle(Color.textSecondary)
                            .lineLimit(1)
                    }
                }
                HStack(spacing: 8) {
                    Text(receive > 0 ? app.formatCrypto(receive) : "0")
                        .font(.inter(30, .semibold))
                        .foregroundStyle(receive > 0 ? Color.textPrimary : Color.textTertiary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button {
                        showGetPicker = true
                    } label: {
                        coinChip(get)
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                Text(receive > 0 ? "≈ \(app.fiat(receive * get.price))" : "You receive")
                    .font(.inter(12, .medium))
                    .foregroundStyle(Color.textTertiary)
            }
            .padding(16)
            .cardStyle(20)

            // Quote details
            VStack(spacing: 0) {
                quoteRow("Rate", "1 \(pay.symbol) ≈ \(app.formatCrypto(get.price > 0 ? pay.price / get.price : 0)) \(get.symbol)")
                Divider().opacity(0.6)
                quoteRow("Network fee", "Free (mock)")
                Divider().opacity(0.6)
                quoteRow("Price impact", "0.00%")
                Divider().opacity(0.6)
                quoteRow("Provider", "Trust Larp Router")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 4)
            .cardStyle(18)
            .padding(.top, 8)

            PrimaryButton(title: payAmount > 0 && !valid ? (tooMuch ? "Insufficient balance" : "Select different assets") : "Preview Swap", enabled: valid) {
                showConfirm = true
            }
            .padding(.top, 4)

            Text("Rates and balances are mock values for UI demonstration only.")
                .font(.inter(11))
                .foregroundStyle(Color.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 28)
    }

    private func coinChip(_ coin: Coin) -> some View {
        HStack(spacing: 6) {
            CoinIcon(coin: coin, size: 26)
            Text(coin.symbol)
                .font(.inter(14, .semibold))
                .foregroundStyle(Color.textPrimary)
            Image(systemName: "chevron.down")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color.textSecondary)
        }
        .padding(.leading, 6)
        .padding(.trailing, 10)
        .frame(height: 40)
        .background(Color.surface2)
        .clipShape(Capsule())
    }

    private func quoteRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.inter(13))
                .foregroundStyle(Color.textSecondary)
            Spacer(minLength: 8)
            Text(value)
                .font(.inter(13, .medium))
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
        }
        .padding(.vertical, 11)
    }

    private func performSwap() {
        guard payAmount > 0 else { return }
        guard paySymbol != getSymbol else {
            errorMessage = "Pick two different assets to swap between."
            return
        }
        if payAmount > (app.coin(paySymbol)?.holding ?? 0) + 0.00000001 {
            errorMessage = "You don't have enough \(paySymbol) for this swap."
            return
        }
        if let tx = app.swap(from: paySymbol, to: getSymbol, payAmount: payAmount) {
            successTx = tx
        } else {
            errorMessage = "The swap could not be completed with the current balance."
        }
    }
}
