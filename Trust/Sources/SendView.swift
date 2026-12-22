import SwiftUI
import UIKit

struct SendView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    var initialSymbol: String = "BTC"

    @State private var symbol: String = ""
    @State private var address: String = ""
    @State private var amountText: String = ""
    @State private var showAsset = false
    @State private var showScanner = false
    @State private var showConfirm = false
    @State private var errorMessage: String?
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
        .fullScreenCover(isPresented: $showScanner) {
            ScannerSheet()
        }
        .alert("Confirm Send", isPresented: $showConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Send") { performSend() }
        } message: {
            if let coin = app.coin(symbol) {
                Text("Send \(app.formatCrypto(amount)) \(coin.symbol) (\(app.fiat(amount * coin.price))) to \(app.shortAddress(trimmedAddress)) on \(coin.network)?\n\nThis is a mock transfer.")
            }
        }
        .alert("Cannot Send", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
        .fullScreenCover(item: $successTx) { tx in
            SuccessView(
                title: "Sent",
                message: "\(app.formatCrypto(tx.amountCoin)) \(tx.symbol) was sent to \(app.shortAddress(tx.toAddress)).\n\nThis is a mock transfer — no real funds moved.",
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

    private var trimmedAddress: String {
        address.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var amount: Double {
        Double(amountText) ?? 0
    }

    private func feeUSD(_ coin: Coin) -> Double {
        if coin.symbol == "BTC" { return 0.88 }
        if coin.symbol == "ETH" { return 0.42 }
        if coin.isToken { return 0.18 }
        return 0.05
    }

    private func validationError(_ coin: Coin) -> String? {
        if trimmedAddress.count < 16 {
            return "Enter a valid recipient address. You can paste one or pick a saved contact."
        }
        if amount <= 0 {
            return "Enter an amount greater than zero."
        }
        if amount > coin.holding + 0.00000001 {
            return "You don't have enough \(coin.symbol). Available: \(app.formatCrypto(coin.holding)) \(coin.symbol)."
        }
        return nil
    }

    @ViewBuilder
    private func content(_ coin: Coin) -> some View {
        let fee = feeUSD(coin)
        let usdValue = amount * coin.price

        VStack(spacing: 0) {
            BackHeader(
                title: "Send \(coin.symbol)",
                trailing: AnyView(
                    Button {
                        showScanner = true
                    } label: {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Color.textPrimary)
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(PressableButtonStyle())
                )
            )

            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    // Asset
                    Button {
                        showAsset = true
                    } label: {
                        HStack(spacing: 10) {
                            CoinIcon(coin: coin, size: 34)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(coin.name)
                                    .font(.inter(15, .semibold))
                                    .foregroundStyle(Color.textPrimary)
                                Text("\(coin.symbol) · \(coin.network)")
                                    .font(.inter(12))
                                    .foregroundStyle(Color.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Color.textTertiary)
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 56)
                        .cardStyle(16)
                    }
                    .buttonStyle(PressableButtonStyle())

                    // Recipient
                    VStack(alignment: .leading, spacing: 8) {
                        Text("To")
                            .font(.inter(12, .semibold))
                            .foregroundStyle(Color.textSecondary)
                        HStack(spacing: 8) {
                            TextField("Address or domain", text: $address)
                                .font(.inter(15))
                                .foregroundStyle(Color.textPrimary)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                                .lineLimit(1)
                            Button {
                                if let s = UIPasteboard.general.string {
                                    address = s.trimmingCharacters(in: .whitespacesAndNewlines)
                                }
                            } label: {
                                Text("Paste")
                                    .font(.inter(12, .semibold))
                                    .foregroundStyle(Color.primaryButton)
                                    .padding(.horizontal, 10)
                                    .frame(height: 30)
                                    .background(Color.trustBlue.opacity(0.08))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 48)
                        .background(Color.surface2)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        if !app.contacts.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(app.contacts) { c in
                                        Button {
                                            address = c.address
                                        } label: {
                                            HStack(spacing: 6) {
                                                Text(String(c.name.prefix(1)).uppercased())
                                                    .font(.inter(11, .semibold))
                                                    .foregroundStyle(Color.white)
                                                    .frame(width: 22, height: 22)
                                                    .background(Color.primaryButton)
                                                    .clipShape(Circle())
                                                VStack(alignment: .leading, spacing: 0) {
                                                    Text(c.name)
                                                        .font(.inter(12, .medium))
                                                        .foregroundStyle(Color.textPrimary)
                                                        .lineLimit(1)
                                                    Text(app.shortAddress(c.address))
                                                        .font(.inter(10))
                                                        .foregroundStyle(Color.textSecondary)
                                                        .lineLimit(1)
                                                }
                                            }
                                            .padding(.leading, 5)
                                            .padding(.trailing, 10)
                                            .frame(height: 34)
                                            .background(Color.surface)
                                            .clipShape(Capsule())
                                        }
                                        .buttonStyle(PressableButtonStyle())
                                    }
                                }
                            }
                        }
                    }
                    .padding(12)
                    .cardStyle(16)

                    // Amount
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Amount")
                                .font(.inter(12, .semibold))
                                .foregroundStyle(Color.textSecondary)
                            Spacer()
                            Text("Available: \(app.formatCrypto(coin.holding)) \(coin.symbol)")
                                .font(.inter(11, .medium))
                                .foregroundStyle(Color.textSecondary)
                                .lineLimit(1)
                            Button {
                                var s = String(format: "%.8f", max(0, coin.holding))
                                while s.hasSuffix("0") { s.removeLast() }
                                if s.hasSuffix(".") { s.removeLast() }
                                amountText = s
                            } label: {
                                Text("Max")
                                    .font(.inter(11, .semibold))
                                    .foregroundStyle(Color.primaryButton)
                            }
                            .buttonStyle(.plain)
                        }
                        HStack(spacing: 8) {
                            TextField("0.00", text: $amountText)
                                .font(.inter(22, .semibold))
                                .foregroundStyle(Color.textPrimary)
                                .keyboardType(.decimalPad)
                                .onChange(of: amountText) { _, newValue in
                                    let filtered = newValue.filter { "0123456789.".contains($0) }
                                    // keep only the first decimal separator
                                    var seenDot = false
                                    var cleaned = ""
                                    for ch in filtered {
                                        if ch == "." {
                                            if seenDot { continue }
                                            seenDot = true
                                        }
                                        cleaned.append(ch)
                                    }
                                    if cleaned != newValue { amountText = cleaned }
                                }
                            Text(coin.symbol)
                                .font(.inter(15, .semibold))
                                .foregroundStyle(Color.textSecondary)
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 54)
                        .background(Color.surface2)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        if amount > 0 {
                            Text("≈ \(app.fiat(usdValue))")
                                .font(.inter(13, .medium))
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                    .padding(12)
                    .cardStyle(16)

                    // Summary
                    VStack(spacing: 0) {
                        summaryRow("Network", coin.network)
                        Divider().opacity(0.6)
                        summaryRow("Network fee", app.fiat(fee))
                        Divider().opacity(0.6)
                        summaryRow("Speed", "~1 minute (mock)")
                        Divider().opacity(0.6)
                        summaryRow("Total value", app.fiat(usdValue), bold: true)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                    .cardStyle(16)

                    Text("Demo transfer only. No blockchain transaction is created or broadcast.")
                        .font(.inter(11))
                        .foregroundStyle(Color.textTertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.top, 2)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 20)
            }
            .scrollDismissesKeyboard(.interactively)

            PrimaryButton(title: "Continue", enabled: trimmedAddress.count >= 16 && amount > 0) {
                if let err = validationError(coin) {
                    errorMessage = err
                } else {
                    showConfirm = true
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    private func summaryRow(_ label: String, _ value: String, bold: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(.inter(13))
                .foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value)
                .font(.inter(13, bold ? .semibold : .medium))
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
        }
        .padding(.vertical, 10)
    }

    private func performSend() {
        guard let coin = app.coin(symbol) else { return }
        let fee = feeUSD(coin)
        if let tx = app.send(symbol: coin.symbol, amount: amount, to: trimmedAddress, feeUSD: fee) {
            amountText = ""
            address = ""
            successTx = tx
        } else {
            errorMessage = "The transfer could not be completed. Check the amount and try again."
        }
    }
}
