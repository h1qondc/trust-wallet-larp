import SwiftUI
import UIKit

enum HomeSegment {
    case crypto, nfts
}

struct Promo: Identifiable {
    let id: Int
    let icon: String
    let tint: String
    let title: String
    let cta: String
}

extension Promo {
    static let samples: [Promo] = [
        Promo(id: 0, icon: "gift.fill", tint: "#0500FF", title: "Earn up to 210 Trust Points daily to unlock future rewards", cta: "Check now"),
        Promo(id: 1, icon: "creditcard.fill", tint: "#2D9FFF", title: "Buy crypto cheaper with Binance P2P today", cta: "Buy crypto"),
        Promo(id: 2, icon: "arrow.down.to.line", tint: "#0FA36B", title: "Add crypto from Binance or Coinbase", cta: "Deposit now"),
    ]
}

struct PromoCard: View {
    let promo: Promo
    let onAction: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(hex: promo.tint).opacity(0.14))
                    .frame(width: 58, height: 58)
                Image(systemName: promo.icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Color(hex: promo.tint))
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(promo.title)
                    .font(.inter(13, .medium))
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    Text(promo.cta)
                        .font(.inter(13, .semibold))
                        .foregroundStyle(Color.primaryButton)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.primaryButton)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(16)
        .padding(.trailing, 30)
        .contentShape(Rectangle())
        .onTapGesture { onAction() }
        .overlay(alignment: .topTrailing) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.textSecondary)
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
            .padding(.trailing, 2)
        }
    }
}

struct NFTCard: View {
    let nft: NFTItem

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(LinearGradient(colors: nft.colors.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 138)
                Text(nft.emoji)
                    .font(.system(size: 58))
                    .shadow(color: Color.black.opacity(0.18), radius: 8, y: 4)
            }
            Text(nft.name)
                .font(.inter(14, .medium))
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
            HStack(spacing: 4) {
                Text(nft.collection)
                    .font(.inter(12))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text("Ξ \(String(format: "%.2f", nft.priceETH))")
                    .font(.inter(12, .semibold))
                    .foregroundStyle(Color.textPrimary)
            }
        }
    }
}

struct HomeView: View {
    @EnvironmentObject var app: AppState
    @State private var searchText = ""
    @State private var segment: HomeSegment = .crypto
    @State private var promoPage = 0
    @Namespace private var segmentNS

    @State private var showNotifications = false
    @State private var showScanner = false
    @State private var showMore = false
    @State private var showWalletSheet = false
    @State private var showBuy = false
    @State private var showSell = false
    @State private var showSend = false
    @State private var showReceive = false
    @State private var showHistory = false
    @State private var showAddWallet = false
    @State private var showAddressBook = false
    @State private var selectedNFT: NFTItem?

    private let promos = Promo.samples

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        SearchBar(text: $searchText, placeholder: "Search")
                        walletRow
                        balanceBlock
                        actionsRow
                        if !app.promosDismissed {
                            promoCarousel
                        }
                        segmentRow
                        content
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                    .padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.immediately)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { symbol in
                AssetDetailView(symbol: symbol)
            }
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .sheet(isPresented: $showWalletSheet) {
            WalletSwitcherSheet()
                .presentationDetents([.medium, .large])
                .themed(app)
        }
        .sheet(isPresented: $showAddWallet) {
            AddWalletSheet()
                .presentationDetents([.height(380)])
                .themed(app)
        }
        .sheet(isPresented: $showAddressBook) {
            NavigationStack {
                AddressBookView()
            }
            .themed(app)
        }
        .sheet(item: $selectedNFT) { nft in
            NFTDetailSheet(nft: nft)
                .presentationDetents([.large])
                .themed(app)
        }
        .fullScreenCover(isPresented: $showScanner) {
            ScannerSheet()
        }
        .fullScreenCover(isPresented: $showBuy) {
            BuyView().themed(app)
        }
        .fullScreenCover(isPresented: $showSell) {
            SellView().themed(app)
        }
        .fullScreenCover(isPresented: $showSend) {
            SendView().themed(app)
        }
        .fullScreenCover(isPresented: $showReceive) {
            ReceiveView().themed(app)
        }
        .fullScreenCover(isPresented: $showHistory) {
            HistoryView().themed(app)
        }
        .confirmationDialog("More", isPresented: $showMore, titleVisibility: .hidden) {
            Button("Copy wallet address") {
                UIPasteboard.general.string = app.activeWallet.address
                app.showToast("Address copied")
            }
            Button("Add Wallet") { showAddWallet = true }
            Button("Address Book") { showAddressBook = true }
            Button("Settings") { app.selectedTab = .settings }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Header

    private var header: some View {
        HeaderBar(
            title: "Home",
            leadingIcon: "gearshape.fill",
            leadingAction: { app.selectedTab = .settings },
            trailing: AnyView(
                Button {
                    showNotifications = true
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(Color.textPrimary)
                            .frame(width: 40, height: 40)
                        if app.unreadCount > 0 {
                            Circle()
                                .fill(Color.trustBlue)
                                .frame(width: 8, height: 8)
                                .offset(x: -9, y: 9)
                        }
                    }
                }
                .buttonStyle(PressableButtonStyle())
            )
        )
    }

    // MARK: - Wallet row

    private var walletRow: some View {
        HStack(spacing: 6) {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    app.hideBalances.toggle()
                }
            } label: {
                Image(systemName: app.hideBalances ? "eye.slash.fill" : "eye.fill")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.textSecondary)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)

            Button {
                showWalletSheet = true
            } label: {
                HStack(spacing: 5) {
                    Text(app.activeWallet.name)
                        .font(.inter(15, .medium))
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Color.textSecondary)
                }
            }
            .buttonStyle(.plain)

            Spacer()

            HStack(spacing: 6) {
                walletTool(icon: "doc.on.doc") {
                    UIPasteboard.general.string = app.activeWallet.address
                    app.showToast("Address copied")
                }
                walletTool(icon: "qrcode.viewfinder") {
                    showScanner = true
                }
                walletTool(icon: "ellipsis") {
                    showMore = true
                }
            }
        }
    }

    private func walletTool(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.textPrimary)
                .frame(width: 32, height: 32)
                .background(Color.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - Balance & actions

    private var balanceBlock: some View {
        Text(app.fiat(app.totalUSD, hideable: true))
            .font(.inter(34, .semibold))
            .foregroundStyle(Color.textPrimary)
            .lineLimit(1)
            .minimumScaleFactor(0.55)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var actionsRow: some View {
        HStack(spacing: 4) {
            QuickActionButton(icon: "arrow.up", title: "Send") { showSend = true }
            QuickActionButton(icon: "arrow.down", title: "Receive") { showReceive = true }
            QuickActionButton(icon: "creditcard.fill", title: "Buy") { showBuy = true }
            QuickActionButton(icon: "building.columns.fill", title: "Sell") { showSell = true }
            QuickActionButton(icon: "clock.arrow.circlepath", title: "History") { showHistory = true }
        }
        .padding(.top, 2)
    }

    // MARK: - Promo carousel

    private var promoCarousel: some View {
        VStack(spacing: 8) {
            TabView(selection: $promoPage) {
                ForEach(promos) { promo in
                    PromoCard(promo: promo, onAction: { handlePromo(promo) }, onClose: {
                        withAnimation(.easeOut(duration: 0.2)) {
                            app.promosDismissed = true
                        }
                    })
                    .tag(promo.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 96)

            HStack(spacing: 5) {
                ForEach(promos.indices, id: \.self) { i in
                    Capsule()
                        .fill(i == promoPage ? Color.textPrimary : Color.textTertiary.opacity(0.35))
                        .frame(width: i == promoPage ? 16 : 6, height: 4)
                        .animation(.easeInOut(duration: 0.2), value: promoPage)
                }
            }
        }
    }

    private func handlePromo(_ promo: Promo) {
        switch promo.id {
        case 0:
            app.showToast("You have 210 Trust Points available today")
        case 1:
            showBuy = true
        default:
            showReceive = true
        }
    }

    // MARK: - Segmented tabs

    private var segmentRow: some View {
        HStack(spacing: 0) {
            segmentButton("Crypto", .crypto)
            segmentButton("NFTs", .nfts)
        }
        .padding(.top, 2)
    }

    private func segmentButton(_ title: String, _ value: HomeSegment) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                segment = value
            }
        } label: {
            VStack(spacing: 8) {
                Text(title)
                    .font(.inter(15, segment == value ? .semibold : .medium))
                    .foregroundStyle(segment == value ? Color.textPrimary : Color.textSecondary)
                ZStack {
                    Capsule().fill(Color.clear).frame(width: 26, height: 3)
                    if segment == value {
                        Capsule()
                            .fill(Color.primaryButton)
                            .frame(width: 26, height: 3)
                            .matchedGeometryEffect(id: "segment", in: segmentNS)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Content

    private var filteredCoins: [Coin] {
        let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty { return app.portfolio }
        return app.coins.filter {
            $0.name.lowercased().contains(q) || $0.symbol.lowercased().contains(q)
        }
    }

    @ViewBuilder
    private var content: some View {
        if segment == .crypto {
            let list = filteredCoins
            if list.isEmpty {
                EmptyStateView(title: "No assets found", subtitle: "Try searching for a coin name or ticker symbol.")
            } else {
                VStack(spacing: 0) {
                    ForEach(list) { coin in
                        NavigationLink(value: coin.symbol) {
                            CoinListRow(coin: coin, showHolding: searchText.isEmpty, searchMode: !searchText.isEmpty)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 2)
            }
        } else {
            nftGrid
        }
    }

    private var nftGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 14) {
            ForEach(NFTItem.samples) { nft in
                Button {
                    selectedNFT = nft
                } label: {
                    NFTCard(nft: nft)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
