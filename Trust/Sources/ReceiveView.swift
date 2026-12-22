import SwiftUI
import UIKit

struct ReceiveView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    var initialSymbol: String? = nil

    @State private var path: [String] = []
    @State private var search = ""
    @State private var networkFilter = "All Networks"
    @State private var showScanner = false

    private var networks: [String] {
        Array(Set(app.coins.map { $0.network })).sorted()
    }

    private var filtered: [Coin] {
        var list = app.coins
        if networkFilter != "All Networks" {
            list = list.filter { $0.network == networkFilter }
        }
        let q = search.trimmingCharacters(in: .whitespaces).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.name.lowercased().contains(q) || $0.symbol.lowercased().contains(q) || $0.network.lowercased().contains(q)
            }
        }
        return list.sorted { $0.rank < $1.rank }
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                HeaderBar(
                    title: "Receive",
                    leadingIcon: "xmark",
                    leadingAction: { dismiss() },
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

                VStack(spacing: 10) {
                    SearchBar(text: $search, placeholder: "Search")
                    HStack {
                        Menu {
                            Button("All Networks") { networkFilter = "All Networks" }
                            ForEach(networks, id: \.self) { n in
                                Button(n) { networkFilter = n }
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Text(networkFilter)
                                    .font(.inter(13, .semibold))
                                    .foregroundStyle(Color.textPrimary)
                                    .lineLimit(1)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(Color.textSecondary)
                            }
                            .padding(.horizontal, 12)
                            .frame(height: 34)
                            .background(Color.surface)
                            .clipShape(Capsule())
                        }
                        Spacer()
                        Text("\(filtered.count) assets")
                            .font(.inter(12, .medium))
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 6)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        if filtered.isEmpty {
                            EmptyStateView(title: "No assets found", subtitle: "Try a different search or network filter.")
                        } else {
                            ForEach(filtered) { coin in
                                NavigationLink(value: coin.symbol) {
                                    receiveRow(coin)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.immediately)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { sym in
                ReceiveDetailView(symbol: sym)
            }
        }
        .onAppear {
            if let s = initialSymbol, app.coin(s) != nil, path.isEmpty {
                path = [s]
            }
        }
        .fullScreenCover(isPresented: $showScanner) {
            ScannerSheet()
        }
    }

    private func receiveRow(_ coin: Coin) -> some View {
        HStack(spacing: 12) {
            CoinIcon(coin: coin, size: 40)
            VStack(alignment: .leading, spacing: 3) {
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
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.textTertiary)
        }
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }
}

struct ReceiveDetailView: View {
    @EnvironmentObject var app: AppState
    let symbol: String
    @State private var copied = false

    var body: some View {
        Group {
            if let coin = app.coin(symbol) {
                content(coin)
            } else {
                VStack(spacing: 10) {
                    Text("Asset unavailable")
                        .font(.inter(17, .semibold))
                        .foregroundStyle(Color.textPrimary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.appBackground.ignoresSafeArea())
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private func content(_ coin: Coin) -> some View {
        VStack(spacing: 0) {
            BackHeader(title: "Receive \(coin.symbol)")

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Coin identity
                    VStack(spacing: 8) {
                        CoinIcon(coin: coin, size: 58)
                        Text(coin.name)
                            .font(.inter(20, .semibold))
                            .foregroundStyle(Color.textPrimary)
                        HStack(spacing: 6) {
                            Circle().fill(Color.positive).frame(width: 7, height: 7)
                            Text(coin.network)
                                .font(.inter(13, .medium))
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                    .padding(.top, 6)

                    // QR card
                    VStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color.white)
                                .frame(width: 246, height: 246)
                                .shadow(color: Color.black.opacity(0.06), radius: 16, y: 6)
                            QRCodeView(text: coin.address, size: 214)
                                .frame(width: 214, height: 214)
                            // center badge
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 46, height: 46)
                                CoinIcon(coin: coin, size: 36)
                            }
                        }

                        VStack(spacing: 4) {
                            Text("Your \(coin.symbol) address")
                                .font(.inter(14, .semibold))
                                .foregroundStyle(Color.textPrimary)
                            Text("Only send \(coin.symbol) on \(coin.network) to this address.")
                                .font(.inter(12))
                                .foregroundStyle(Color.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.vertical, 18)
                    .frame(maxWidth: .infinity)
                    .cardStyle(22)

                    // Address
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Address")
                                .font(.inter(12, .semibold))
                                .foregroundStyle(Color.textSecondary)
                            Spacer()
                            Text(coin.symbol)
                                .font(.inter(11, .semibold))
                                .foregroundStyle(Color.textSecondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.surface2)
                                .clipShape(Capsule())
                        }
                        Text(coin.address)
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundStyle(Color.textPrimary)
                            .multilineTextAlignment(.leading)
                            .lineSpacing(3)
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle(16)

                    // Actions
                    VStack(spacing: 10) {
                        PrimaryButton(title: copied ? "Copied!" : "Copy Address") {
                            UIPasteboard.general.string = coin.address
                            copied = true
                            app.showToast("\(coin.symbol) address copied")
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                copied = false
                            }
                        }
                        ShareLink(item: coin.address) {
                            Text("Share Address")
                                .font(.inter(16, .semibold))
                                .foregroundStyle(Color.textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color.surface)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }

                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color(hex: "#D97706"))
                        Text("Demo address — never send real funds to it.")
                            .font(.inter(11, .medium))
                            .foregroundStyle(Color.textSecondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(hex: "#F59E0B").opacity(0.1))
                    .clipShape(Capsule())
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
    }
}
