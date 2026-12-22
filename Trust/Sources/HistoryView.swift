import SwiftUI
import UIKit

struct HistoryView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var filter = "All"
    @State private var selected: Transaction?

    private let filters = ["All", "Buy", "Sell", "Send", "Receive", "Swap"]

    private var filtered: [Transaction] {
        let sorted = app.transactions.sorted { $0.date > $1.date }
        if filter == "All" { return sorted }
        return sorted.filter { $0.kind.label == filter }
    }

    var body: some View {
        VStack(spacing: 0) {
            HeaderBar(
                title: "History",
                leadingIcon: "xmark",
                leadingAction: { dismiss() }
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(filters, id: \.self) { f in
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                filter = f
                            }
                        } label: {
                            Text(f)
                                .font(.inter(13, .semibold))
                                .foregroundStyle(filter == f ? Color.white : Color.textPrimary)
                                .padding(.horizontal, 14)
                                .frame(height: 34)
                                .background(filter == f ? Color.primaryButton : Color.surface)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 6)

            if filtered.isEmpty {
                ScrollView {
                    EmptyStateView(
                        title: "No \(filter == "All" ? "" : filter.lowercased() + " ")transactions yet",
                        subtitle: "Activity from Buy, Sell, Swap, Send and Receive will appear here."
                    )
                    .padding(.top, 40)
                }
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(filtered) { tx in
                            Button {
                                selected = tx
                            } label: {
                                TxRow(tx: tx)
                            }
                            .buttonStyle(.plain)
                            if tx.id != filtered.last?.id {
                                Divider().opacity(0.6)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)

                    Text("All activity is simulated demo data.")
                        .font(.inter(11))
                        .foregroundStyle(Color.textTertiary)
                        .padding(.bottom, 28)
                }
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
        .sheet(item: $selected) { tx in
            TxDetailSheet(tx: tx)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
    }
}

struct TxDetailSheet: View {
    @EnvironmentObject var app: AppState
    let tx: Transaction

    private var isIncoming: Bool {
        tx.kind == .buy || tx.kind == .receive || tx.kind == .swap
    }

    private var accent: Color {
        switch tx.kind {
        case .buy: return Color.primaryButton
        case .sell: return Color(hex: "#D97706")
        case .send: return Color.negative
        case .receive: return Color.positive
        case .swap: return Color.trustCyan
        }
    }

    private var amountLine: String {
        let sign = isIncoming ? "+" : "-"
        return "\(sign)\(app.formatCrypto(tx.amountCoin)) \(tx.symbol)"
    }

    private var shortHash: String {
        guard tx.txHash.count > 18 else { return tx.txHash }
        return "\(tx.txHash.prefix(10))…\(tx.txHash.suffix(6))"
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Transaction")
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(accent.opacity(0.14))
                                .frame(width: 64, height: 64)
                            Image(systemName: tx.kind.icon)
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundStyle(accent)
                        }
                        Text(tx.title)
                            .font(.inter(18, .semibold))
                            .foregroundStyle(Color.textPrimary)
                            .multilineTextAlignment(.center)
                        Text(amountLine)
                            .font(.inter(28, .semibold))
                            .foregroundStyle(isIncoming ? Color.positive : Color.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        Text(app.fiat(tx.valueUSD))
                            .font(.inter(14, .medium))
                            .foregroundStyle(Color.textSecondary)
                        HStack(spacing: 5) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 12, weight: .semibold))
                            Text(tx.status)
                                .font(.inter(12, .semibold))
                        }
                        .foregroundStyle(Color.positive)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.positiveTint)
                        .clipShape(Capsule())
                    }
                    .padding(.top, 8)

                    VStack(spacing: 0) {
                        detailRow("Type", tx.kind.label)
                        Divider().opacity(0.6)
                        detailRow("Date", app.dateString(tx.date))
                        Divider().opacity(0.6)
                        detailRow("Amount", "\(app.formatCrypto(tx.amountCoin)) \(tx.symbol)")
                        Divider().opacity(0.6)
                        detailRow("Value", app.fiat(tx.valueUSD))
                        if tx.feeUSD > 0 {
                            Divider().opacity(0.6)
                            detailRow("Network fee", app.fiat(tx.feeUSD))
                        }
                        Divider().opacity(0.6)
                        detailRow("Network", app.coin(tx.symbol)?.network ?? "—")
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                    .cardStyle(18)

                    VStack(spacing: 0) {
                        addressRow("From", tx.fromAddress)
                        Divider().opacity(0.6)
                        addressRow("To", tx.toAddress)
                        Divider().opacity(0.6)
                        HStack(spacing: 8) {
                            Text("Tx hash")
                                .font(.inter(12))
                                .foregroundStyle(Color.textSecondary)
                            Spacer(minLength: 8)
                            Text(shortHash)
                                .font(.system(size: 12, weight: .medium, design: .monospaced))
                                .foregroundStyle(Color.textPrimary)
                                .lineLimit(1)
                            Button {
                                UIPasteboard.general.string = tx.txHash
                                app.showToast("Transaction hash copied")
                            } label: {
                                Image(systemName: "doc.on.doc")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Color.primaryButton)
                                    .frame(width: 28, height: 28)
                                    .background(Color.trustBlue.opacity(0.08))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                        .padding(.vertical, 10)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                    .cardStyle(18)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Note")
                            .font(.inter(12, .semibold))
                            .foregroundStyle(Color.textSecondary)
                        Text(tx.note)
                            .font(.inter(13))
                            .foregroundStyle(Color.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle(18)

                    HStack(spacing: 6) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.textSecondary)
                        Text("Simulated transaction — nothing happened on-chain.")
                            .font(.inter(11, .medium))
                            .foregroundStyle(Color.textSecondary)
                    }
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, 16)
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.inter(13))
                .foregroundStyle(Color.textSecondary)
            Spacer(minLength: 12)
            Text(value)
                .font(.inter(13, .semibold))
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 10)
    }

    private func addressRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(.inter(13))
                .foregroundStyle(Color.textSecondary)
            Spacer(minLength: 12)
            Text(value)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
                .truncationMode(.middle)
        }
        .padding(.vertical, 10)
    }
}
