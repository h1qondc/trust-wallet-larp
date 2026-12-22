import SwiftUI

struct Coin: Identifiable, Codable, Hashable {
    let id: String
    let symbol: String
    let name: String
    let price: Double
    let change24h: Double
    let network: String
    let color: String
    let about: String
    var holding: Double
    let address: String
    let rank: Int
    let logoAsset: String
    let chain: String
    let isToken: Bool

    var logoName: String { "Coin_" + logoAsset }
    var valueUSD: Double { holding * price }
    var colorValue: Color { Color(hex: color) }
}

struct CoinSeed: Codable {
    let coins: [Coin]
}

struct CurrencyOption: Identifiable, Hashable {
    let code: String
    let name: String
    let symbol: String
    let flag: String
    let rate: Double      // USD -> local
    let decimals: Int
    var symbolAfter: Bool = false
    var id: String { code }
}

struct LanguageOption: Identifiable, Hashable {
    let code: String
    let flag: String
    let name: String
    var id: String { code }
}

enum ThemeMode: String, CaseIterable, Codable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum TxKind: String, Codable {
    case buy, sell, send, receive, swap

    var icon: String {
        switch self {
        case .buy: return "creditcard.fill"
        case .sell: return "building.columns.fill"
        case .send: return "arrow.up"
        case .receive: return "arrow.down"
        case .swap: return "arrow.left.arrow.right"
        }
    }

    var label: String {
        switch self {
        case .buy: return "Buy"
        case .sell: return "Sell"
        case .send: return "Send"
        case .receive: return "Receive"
        case .swap: return "Swap"
        }
    }
}

struct Transaction: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var kind: TxKind
    var title: String
    var symbol: String
    var amountCoin: Double
    var valueUSD: Double
    var date: Date
    var status: String
    var txHash: String
    var fromAddress: String
    var toAddress: String
    var feeUSD: Double
    var note: String
}

struct WalletAccount: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var address: String
    var isWatchOnly: Bool
}

struct Contact: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var address: String
}

struct NFTItem: Identifiable, Hashable {
    let id: String
    let name: String
    let collection: String
    let emoji: String
    let priceETH: Double
    let colors: [String]
}

extension NFTItem {
    static let samples: [NFTItem] = [
        NFTItem(id: "nft1", name: "Pudgy Penguin #4821", collection: "Pudgy Penguins", emoji: "🐧", priceETH: 9.85, colors: ["#1D4ED8", "#60A5FA"]),
        NFTItem(id: "nft2", name: "Bored Ape #7712", collection: "Bored Ape Yacht Club", emoji: "🦍", priceETH: 12.4, colors: ["#0F766E", "#34D399"]),
        NFTItem(id: "nft3", name: "Azuki #2210", collection: "Azuki", emoji: "🐉", priceETH: 3.2, colors: ["#7C2D12", "#FB923C"]),
        NFTItem(id: "nft4", name: "Mad Lad #188", collection: "Mad Lads", emoji: "😎", priceETH: 6.55, colors: ["#111827", "#6B7280"]),
        NFTItem(id: "nft5", name: "Moonbird #903", collection: "Moonbirds", emoji: "🦉", priceETH: 2.75, colors: ["#4C1D95", "#A78BFA"]),
        NFTItem(id: "nft6", name: "Milady #7721", collection: "Milady Maker", emoji: "🎀", priceETH: 3.05, colors: ["#BE185D", "#F9A8D4"]),
    ]
}

struct DappItem: Identifiable, Hashable {
    let id: String
    let name: String
    let domain: String
    let letter: String
    let color: String
    let category: String
    let description: String
}

extension DappItem {
    static let samples: [DappItem] = [
        DappItem(id: "uniswap", name: "Uniswap", domain: "app.uniswap.org", letter: "U", color: "#FF007A", category: "DeFi", description: "Swap and provide liquidity across thousands of tokens on Ethereum and layer-2 networks."),
        DappItem(id: "pancake", name: "PancakeSwap", domain: "pancakeswap.finance", letter: "P", color: "#1FC7D4", category: "DeFi", description: "Trade, earn and win crypto on the most popular decentralized platform in the galaxy."),
        DappItem(id: "opensea", name: "OpenSea", domain: "opensea.io", letter: "O", color: "#2081E2", category: "NFT", description: "Discover, collect and sell extraordinary NFTs from collections across many blockchains."),
        DappItem(id: "aave", name: "Aave", domain: "app.aave.com", letter: "A", color: "#B6509E", category: "DeFi", description: "Supply, borrow and earn interest on your crypto assets in a non-custodial liquidity market."),
        DappItem(id: "jupiter", name: "Jupiter", domain: "jup.ag", letter: "J", color: "#C7F284", category: "DeFi", description: "The leading swap aggregator on Solana, routing trades across all major liquidity pools."),
        DappItem(id: "stargate", name: "Stargate", domain: "stargate.finance", letter: "S", color: "#5B4BFF", category: "Bridges", description: "Move native assets across chains with unified liquidity and instant guaranteed finality."),
        DappItem(id: "magiceden", name: "Magic Eden", domain: "magiceden.io", letter: "M", color: "#E42575", category: "NFT", description: "The leading cross-chain NFT marketplace for Solana, Bitcoin, Ethereum and Polygon."),
        DappItem(id: "curve", name: "Curve", domain: "curve.fi", letter: "C", color: "#3A5BD9", category: "DeFi", description: "A low-slippage decentralized exchange optimized for stablecoin trading and liquidity."),
        DappItem(id: "blur", name: "Blur", domain: "blur.io", letter: "B", color: "#FF8700", category: "NFT", description: "A fast NFT marketplace and aggregator built for pro traders and collectors."),
        DappItem(id: "axie", name: "Axie Infinity", domain: "app.axieinfinity.com", letter: "X", color: "#0055D5", category: "Gaming", description: "Collect, battle and trade Axies in a player-owned fantasy universe."),
        DappItem(id: "sandbox", name: "The Sandbox", domain: "sandbox.game", letter: "T", color: "#00ADEF", category: "Gaming", description: "Create, own and monetize voxel worlds and experiences in a virtual gaming metaverse."),
        DappItem(id: "lido", name: "Lido", domain: "stake.lido.fi", letter: "L", color: "#3CA5FF", category: "DeFi", description: "Stake ETH and receive stETH, a liquid token that can be used across DeFi."),
        DappItem(id: "trustpredict", name: "Trust Predictions", domain: "trustwallet.com", letter: "TP", color: "#0500FF", category: "DeFi", description: "Trade on real-world events — crypto, politics, sports and more — directly from your wallet."),
        DappItem(id: "trustperps", name: "Trust Perps", domain: "trustwallet.com", letter: "TR", color: "#1B1B1C", category: "DeFi", description: "Trade perpetual futures on crypto markets with deep liquidity and transparent fees."),
    ]
}

struct AppNotification: Identifiable, Hashable {
    var id: UUID = UUID()
    let title: String
    let body: String
    let time: String
    let icon: String
    let tint: String
    var isRead: Bool

    static let samples: [AppNotification] = [
        AppNotification(title: "Price alert", body: "Bitcoin (BTC) is down 1.24% in the last 24 hours.", time: "2m ago", icon: "bell.fill", tint: "#0500FF", isRead: false),
        AppNotification(title: "Purchase complete", body: "Your buy order for Bitcoin has been completed.", time: "2h ago", icon: "checkmark.circle.fill", tint: "#0FA36B", isRead: false),
        AppNotification(title: "Received USDT", body: "You received 50 USDT on Ethereum.", time: "1d ago", icon: "arrow.down.circle.fill", tint: "#2D9FFF", isRead: false),
        AppNotification(title: "Trust Points", body: "You earned 120 points for your recent activity. Keep it up!", time: "2d ago", icon: "star.circle.fill", tint: "#FF8700", isRead: true),
    ]
}

struct PaymentMethod: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let icon: String
    let tint: String
    let badge: String?
}

struct RootTab: Hashable {
    let rawValue: String
    static let home = RootTab(rawValue: "home")
    static let swap = RootTab(rawValue: "swap")
    static let discover = RootTab(rawValue: "discover")
    static let settings = RootTab(rawValue: "settings")
}
