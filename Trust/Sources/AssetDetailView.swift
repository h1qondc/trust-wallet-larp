import SwiftUI

struct AssetDetailView: View {
    @EnvironmentObject var app: AppState
    let symbol: String

    @State private var timeframe = "1D"
    @State private var showBuy = false
    @State private var showSell = false
    @State private var showSend = false
    @State private var showReceive = false

    private let timeframes = ["1H", "1D", "1W", "1M", "1Y"]

    private func trendMultiplier(_ tf: String) -> Double {
        switch tf {
        case "1H": return 0.18
        case "1D": return 1.0
        case "1W": return 3.1
        case "1M": return 6.4
        case "1Y": return 16.0
        default: return 1.0
        }
    }

    private func timeframeChange(_ tf: String, base: Double) -> Double {
        let m = trendMultiplier(tf)
        // keep the 24h percentage exact on the 1D timeframe
        return tf == "1D" ? base : base * m
    }

    var body: some View {
        Group {
            if let coin = app.coin(symbol) {
                content(coin)
            } else {
                VStack(spacing: 12) {
                    EmptyStateView(title: "Asset unavailable", subtitle: "This asset is not part of the demo portfolio.")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.appBackground.ignoresSafeArea())
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $showBuy) {
            BuyView(initialSymbol: symbol).themed(app)
        }
        .fullScreenCover(isPresented: $showSell) {
            SellView(initialSymbol: symbol).themed(app)
        }
        .fullScreenCover(isPresented: $showSend) {
            SendView(initialSymbol: symbol).themed(app)
        }
        .fullScreenCover(isPresented: $showReceive) {
            ReceiveView(initialSymbol: symbol).themed(app)
        }
    }

    @ViewBuilder
    private func content(_ coin: Coin) -> some View {
        let change = timeframeChange(timeframe, base: coin.change24h)
        let series = ChartData.series(seed: "\(coin.symbol)-\(timeframe)", trendPercent: change)
        let chartColor: Color = change >= 0 ? Color.positive : Color.negative

        VStack(spacing: 0) {
            BackHeader(
                title: coin.name,
                trailing: AnyView(
                    ShareLink(item: "\(coin.name) (\(coin.symbol)) is \(app.priceString(coin.price)) — mock data from the Trust UI shell demo.") {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.textPrimary)
                            .frame(width: 40, height: 40)
                    }
                )
            )
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    priceHeader(coin, change: change)

                    chartBlock(series: series, color: chartColor, baseChange: change)

                    balanceCard(coin)

                    actionsRow

                    aboutCard(coin)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 32)
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    private func priceHeader(_ coin: Coin, change: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                CoinIcon(coin: coin, size: 34)
                Text(app.priceString(coin.price))
                    .font(.inter(30, .semibold))
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            HStack(spacing: 8) {
                ChangePill(change: change, compact: false)
                Text("\(timeframe) change")
                    .font(.inter(12))
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private func chartBlock(series: [Double], color: Color, baseChange: Double) -> some View {
        VStack(spacing: 14) {
            ZStack {
                PriceChartView(values: series, color: color)
                    .frame(height: 190)
                    .id("\(symbol)-\(timeframe)")
                // subtle baseline grid
                VStack(spacing: 0) {
                    Divider().opacity(0.35)
                    Spacer()
                    Divider().opacity(0.35)
                    Spacer()
                    Divider().opacity(0.35)
                }
                .frame(height: 190)
                .opacity(0.5)
            }
            .frame(height: 190)
            .padding(.top, 6)

            HStack(spacing: 6) {
                ForEach(timeframes, id: \.self) { tf in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            timeframe = tf
                        }
                    } label: {
                        Text(tf)
                            .font(.inter(13, .semibold))
                            .foregroundStyle(timeframe == tf ? Color.white : Color.textSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 32)
                            .background(timeframe == tf ? Color.primaryButton : Color.clear)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(Color.surface)
            .clipShape(Capsule())
        }
    }

    private func balanceCard(_ coin: Coin) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Your balance")
                    .font(.inter(13, .medium))
                    .foregroundStyle(Color.textSecondary)
                Spacer()
                Text(coin.network)
                    .font(.inter(12, .medium))
                    .foregroundStyle(Color.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.surface2)
                    .clipShape(Capsule())
            }
            Text(app.fiat(coin.valueUSD, hideable: true))
                .font(.inter(24, .semibold))
                .foregroundStyle(Color.textPrimary)
            HStack(spacing: 8) {
                CoinIcon(coin: coin, size: 20)
                Text(app.cryptoAmount(coin.holding, symbol: coin.symbol))
                    .font(.inter(14, .medium))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
                Spacer()
                Text("≈ \(app.priceString(coin.price)) each")
                    .font(.inter(12))
                    .foregroundStyle(Color.textTertiary)
                    .lineLimit(1)
            }
        }
        .padding(16)
        .cardStyle(18)
    }

    private var actionsRow: some View {
        HStack(spacing: 8) {
            detailAction(icon: "creditcard.fill", title: "Buy", prominent: true) { showBuy = true }
            detailAction(icon: "building.columns.fill", title: "Sell", prominent: false) { showSell = true }
            detailAction(icon: "arrow.up", title: "Send", prominent: false) { showSend = true }
            detailAction(icon: "arrow.down", title: "Receive", prominent: false) { showReceive = true }
        }
    }

    private func detailAction(icon: String, title: String, prominent: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(prominent ? Color.white : Color.textPrimary)
                    .frame(width: 46, height: 46)
                    .background(prominent ? Color.primaryButton : Color.surface)
                    .clipShape(Circle())
                Text(title)
                    .font(.inter(12, .medium))
                    .foregroundStyle(Color.textPrimary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func aboutCard(_ coin: Coin) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About \(coin.name)")
                .font(.inter(16, .semibold))
                .foregroundStyle(Color.textPrimary)
            Text(coin.about)
                .font(.inter(14))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Divider().opacity(0.6)
            infoRow("Ticker", coin.symbol)
            infoRow("Network", coin.network)
            infoRow("Asset type", coin.isToken ? "Token" : "Native coin")
            infoRow("24h change", app.percentString(coin.change24h), tint: coin.change24h >= 0 ? Color.positive : Color.negative)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(18)
    }

    private func infoRow(_ label: String, _ value: String, tint: Color = Color.textPrimary) -> some View {
        HStack {
            Text(label)
                .font(.inter(13))
                .foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value)
                .font(.inter(13, .semibold))
                .foregroundStyle(tint)
                .multilineTextAlignment(.trailing)
        }
    }
}
