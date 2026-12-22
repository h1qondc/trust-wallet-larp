import SwiftUI
import Combine

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
}

struct AppSnapshot: Codable {
    var coins: [Coin]
    var transactions: [Transaction]
    var wallets: [WalletAccount]
    var activeWalletID: UUID?
    var contacts: [Contact]
    var currencyCode: String
    var themeMode: ThemeMode
    var language: String
    var hideBalances: Bool
    var promosDismissed: Bool
    var faceIDEnabled: Bool
    var passcodeEnabled: Bool
    var autoLock: String
    var securityScanner: Bool
    var pushEnabled: Bool
    var notifySentReceive: Bool
    var notifyProduct: Bool
    var notifyPrices: Bool
}

final class AppState: ObservableObject {
    @Published var coins: [Coin] = []
    @Published var transactions: [Transaction] = []
    @Published var wallets: [WalletAccount] = []
    @Published var activeWalletID: UUID?
    @Published var contacts: [Contact] = []
    @Published var currencyCode: String = "USD" { didSet { persist() } }
    @Published var themeMode: ThemeMode = .system { didSet { persist() } }
    @Published var language: String = "English" { didSet { persist() } }
    @Published var hideBalances: Bool = false { didSet { persist() } }
    @Published var promosDismissed: Bool = false { didSet { persist() } }
    @Published var faceIDEnabled: Bool = true { didSet { persist() } }
    @Published var passcodeEnabled: Bool = true { didSet { persist() } }
    @Published var autoLock: String = "Immediate" { didSet { persist() } }
    @Published var securityScanner: Bool = true { didSet { persist() } }
    @Published var pushEnabled: Bool = true { didSet { persist() } }
    @Published var notifySentReceive: Bool = true { didSet { persist() } }
    @Published var notifyProduct: Bool = false { didSet { persist() } }
    @Published var notifyPrices: Bool = true { didSet { persist() } }

    @Published var selectedTab: RootTab = .home
    @Published var notifications: [AppNotification] = AppNotification.samples
    @Published var toast: ToastMessage?

    private var loaded = false
    private var toastWork: DispatchWorkItem?
    private let storageKey = "trust.larp.snapshot.v1"

    let currencies: [CurrencyOption] = [
        CurrencyOption(code: "USD", name: "US Dollar", symbol: "$", flag: "🇺🇸", rate: 1.0, decimals: 2),
        CurrencyOption(code: "EUR", name: "Euro", symbol: "€", flag: "🇪🇺", rate: 0.92, decimals: 2),
        CurrencyOption(code: "GBP", name: "British Pound", symbol: "£", flag: "🇬🇧", rate: 0.79, decimals: 2),
        CurrencyOption(code: "JPY", name: "Japanese Yen", symbol: "¥", flag: "🇯🇵", rate: 157.0, decimals: 0),
        CurrencyOption(code: "CNY", name: "Chinese Yuan", symbol: "¥", flag: "🇨🇳", rate: 7.24, decimals: 2),
        CurrencyOption(code: "KRW", name: "South Korean Won", symbol: "₩", flag: "🇰🇷", rate: 1380.0, decimals: 0),
        CurrencyOption(code: "INR", name: "Indian Rupee", symbol: "₹", flag: "🇮🇳", rate: 84.2, decimals: 2),
        CurrencyOption(code: "RUB", name: "Russian Ruble", symbol: "₽", flag: "🇷🇺", rate: 92.5, decimals: 2),
        CurrencyOption(code: "BRL", name: "Brazilian Real", symbol: "R$", flag: "🇧🇷", rate: 5.15, decimals: 2),
        CurrencyOption(code: "TRY", name: "Turkish Lira", symbol: "₺", flag: "🇹🇷", rate: 34.8, decimals: 2),
        CurrencyOption(code: "AED", name: "UAE Dirham", symbol: "د.إ", flag: "🇦🇪", rate: 3.6725, decimals: 2, symbolAfter: true),
        CurrencyOption(code: "AUD", name: "Australian Dollar", symbol: "A$", flag: "🇦🇺", rate: 1.53, decimals: 2),
        CurrencyOption(code: "CAD", name: "Canadian Dollar", symbol: "C$", flag: "🇨🇦", rate: 1.38, decimals: 2),
        CurrencyOption(code: "CHF", name: "Swiss Franc", symbol: "CHF", flag: "🇨🇭", rate: 0.88, decimals: 2),
        CurrencyOption(code: "SGD", name: "Singapore Dollar", symbol: "S$", flag: "🇸🇬", rate: 1.34, decimals: 2),
        CurrencyOption(code: "HKD", name: "Hong Kong Dollar", symbol: "HK$", flag: "🇭🇰", rate: 7.78, decimals: 2),
        CurrencyOption(code: "NZD", name: "New Zealand Dollar", symbol: "NZ$", flag: "🇳🇿", rate: 1.70, decimals: 2),
        CurrencyOption(code: "ZAR", name: "South African Rand", symbol: "R", flag: "🇿🇦", rate: 18.2, decimals: 2),
        CurrencyOption(code: "MXN", name: "Mexican Peso", symbol: "MX$", flag: "🇲🇽", rate: 18.4, decimals: 2),
        CurrencyOption(code: "IDR", name: "Indonesian Rupiah", symbol: "Rp", flag: "🇮🇩", rate: 15850.0, decimals: 0),
        CurrencyOption(code: "THB", name: "Thai Baht", symbol: "฿", flag: "🇹🇭", rate: 34.1, decimals: 2),
        CurrencyOption(code: "VND", name: "Vietnamese Dong", symbol: "₫", flag: "🇻🇳", rate: 25400.0, decimals: 0, symbolAfter: true),
        CurrencyOption(code: "PHP", name: "Philippine Peso", symbol: "₱", flag: "🇵🇭", rate: 57.8, decimals: 2),
        CurrencyOption(code: "MYR", name: "Malaysian Ringgit", symbol: "RM", flag: "🇲🇾", rate: 4.45, decimals: 2),
        CurrencyOption(code: "PLN", name: "Polish Zloty", symbol: "zł", flag: "🇵🇱", rate: 3.98, decimals: 2, symbolAfter: true),
        CurrencyOption(code: "SEK", name: "Swedish Krona", symbol: "kr", flag: "🇸🇪", rate: 10.4, decimals: 2, symbolAfter: true),
        CurrencyOption(code: "NOK", name: "Norwegian Krone", symbol: "kr", flag: "🇳🇴", rate: 10.8, decimals: 2, symbolAfter: true),
        CurrencyOption(code: "DKK", name: "Danish Krone", symbol: "kr", flag: "🇩🇰", rate: 6.86, decimals: 2, symbolAfter: true),
        CurrencyOption(code: "CZK", name: "Czech Koruna", symbol: "Kč", flag: "🇨🇿", rate: 23.2, decimals: 2, symbolAfter: true),
        CurrencyOption(code: "HUF", name: "Hungarian Forint", symbol: "Ft", flag: "🇭🇺", rate: 355.0, decimals: 0, symbolAfter: true),
        CurrencyOption(code: "ILS", name: "Israeli New Shekel", symbol: "₪", flag: "🇮🇱", rate: 3.7, decimals: 2),
        CurrencyOption(code: "SAR", name: "Saudi Riyal", symbol: "﷼", flag: "🇸🇦", rate: 3.75, decimals: 2, symbolAfter: true),
        CurrencyOption(code: "NGN", name: "Nigerian Naira", symbol: "₦", flag: "🇳🇬", rate: 1520.0, decimals: 2),
        CurrencyOption(code: "KES", name: "Kenyan Shilling", symbol: "KSh", flag: "🇰🇪", rate: 129.0, decimals: 2),
        CurrencyOption(code: "EGP", name: "Egyptian Pound", symbol: "E£", flag: "🇪🇬", rate: 48.5, decimals: 2),
        CurrencyOption(code: "ARS", name: "Argentine Peso", symbol: "$", flag: "🇦🇷", rate: 1010.0, decimals: 2),
        CurrencyOption(code: "CLP", name: "Chilean Peso", symbol: "$", flag: "🇨🇱", rate: 940.0, decimals: 0),
        CurrencyOption(code: "COP", name: "Colombian Peso", symbol: "$", flag: "🇨🇴", rate: 4100.0, decimals: 0),
        CurrencyOption(code: "PEN", name: "Peruvian Sol", symbol: "S/", flag: "🇵🇪", rate: 3.72, decimals: 2),
        CurrencyOption(code: "UAH", name: "Ukrainian Hryvnia", symbol: "₴", flag: "🇺🇦", rate: 41.3, decimals: 2),
    ]

    let languages: [LanguageOption] = [
        LanguageOption(code: "en", flag: "🇺🇸", name: "English"),
        LanguageOption(code: "zh-Hans", flag: "🇨🇳", name: "简体中文"),
        LanguageOption(code: "zh-Hant", flag: "🇭🇰", name: "繁體中文"),
        LanguageOption(code: "ja", flag: "🇯🇵", name: "日本語"),
        LanguageOption(code: "ko", flag: "🇰🇷", name: "한국어"),
        LanguageOption(code: "es", flag: "🇪🇸", name: "Español"),
        LanguageOption(code: "fr", flag: "🇫🇷", name: "Français"),
        LanguageOption(code: "de", flag: "🇩🇪", name: "Deutsch"),
        LanguageOption(code: "it", flag: "🇮🇹", name: "Italiano"),
        LanguageOption(code: "pt-BR", flag: "🇧🇷", name: "Português"),
        LanguageOption(code: "ru", flag: "🇷🇺", name: "Русский"),
        LanguageOption(code: "uk", flag: "🇺🇦", name: "Українська"),
        LanguageOption(code: "tr", flag: "🇹🇷", name: "Türkçe"),
        LanguageOption(code: "ar", flag: "🇸🇦", name: "العربية"),
        LanguageOption(code: "hi", flag: "🇮🇳", name: "हिन्दी"),
        LanguageOption(code: "id", flag: "🇮🇩", name: "Bahasa Indonesia"),
        LanguageOption(code: "th", flag: "🇹🇭", name: "ไทย"),
        LanguageOption(code: "vi", flag: "🇻🇳", name: "Tiếng Việt"),
        LanguageOption(code: "nl", flag: "🇳🇱", name: "Nederlands"),
        LanguageOption(code: "pl", flag: "🇵🇱", name: "Polski"),
    ]

    let autoLockOptions: [String] = ["Immediate", "After 1 minute", "After 5 minutes", "After 1 hour", "After 5 hours"]

    let paymentMethods: [PaymentMethod] = [
        PaymentMethod(id: "card", name: "Credit / Debit Card", subtitle: "Visa, Mastercard, Maestro", icon: "creditcard.fill", tint: "#0500FF", badge: "Instant"),
        PaymentMethod(id: "applepay", name: "Apple Pay", subtitle: "Pay with Face ID", icon: "apple.logo", tint: "#1B1B1C", badge: nil),
        PaymentMethod(id: "p2p", name: "Binance P2P", subtitle: "Third-Party Provider", icon: "person.2.fill", tint: "#F3BA2F", badge: "Best rate"),
        PaymentMethod(id: "bank", name: "Bank Transfer", subtitle: "1–3 business days", icon: "building.columns.fill", tint: "#0FA36B", badge: nil),
        PaymentMethod(id: "moonpay", name: "MoonPay", subtitle: "Third-Party Provider", icon: "moon.fill", tint: "#7B2BF9", badge: nil),
        PaymentMethod(id: "mercuryo", name: "Mercuryo", subtitle: "Third-Party Provider", icon: "globe", tint: "#2D9FFF", badge: nil),
    ]

    let payoutMethods: [PaymentMethod] = [
        PaymentMethod(id: "bank", name: "Bank Transfer", subtitle: "1–3 business days", icon: "building.columns.fill", tint: "#0FA36B", badge: "Recommended"),
        PaymentMethod(id: "card", name: "Debit Card", subtitle: "Visa, Mastercard", icon: "creditcard.fill", tint: "#0500FF", badge: nil),
        PaymentMethod(id: "p2p", name: "Binance P2P", subtitle: "Third-Party Provider", icon: "person.2.fill", tint: "#F3BA2F", badge: nil),
    ]

    init() {
        if let snap = loadSnapshot() {
            apply(snap)
        } else {
            seed()
        }
        loaded = true
    }

    // MARK: - Seeding

    private func seed() {
        if let url = Bundle.main.url(forResource: "coins_seed", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let seed = try? JSONDecoder().decode(CoinSeed.self, from: data) {
            coins = seed.coins
        } else {
            coins = []
        }
        let main = WalletAccount(name: "Main wallet", address: "0x7a3F9c2E5b1D4a6F8e0C3b5A7d9E1f2C4b6D8e0F", isWatchOnly: false)
        let watch = WalletAccount(name: "Watch-only", address: "0x2B4d6F8a0C2e4A6c8E0f2B4d6F8a0C2e4A6c8E0f", isWatchOnly: true)
        wallets = [main, watch]
        activeWalletID = main.id
        contacts = [
            Contact(name: "Alex", address: "0x4f8a2C1e9B7d3F5a6C8e0D2b4A6c8E0f2B4d6F8a"),
            Contact(name: "Mia", address: "0x9c1E3b5D7f2A4c6E8b0D3f5A7c9E1b2D4f6A8c0E"),
        ]

        let now = Date()
        transactions = [
            makeSeedTx(.buy, "Bought Bitcoin", "BTC", 0.001016, 100.0, now.addingTimeInterval(-2 * 3600), "via Credit / Debit Card"),
            makeSeedTx(.receive, "Received Ethereum", "ETH", 0.0148, 50.5, now.addingTimeInterval(-26 * 3600), "from 0x8f3a...C21d"),
            makeSeedTx(.swap, "Swapped ETH to USDT", "USDT", 108.5, 108.5, now.addingTimeInterval(-51 * 3600), "Swapped 0.0318 ETH to 108.50 USDT"),
            makeSeedTx(.send, "Sent Ethereum", "ETH", 0.012, 40.95, now.addingTimeInterval(-98 * 3600), "to 0xAb12...9F0c"),
            makeSeedTx(.receive, "Received Bitcoin", "BTC", 0.0012, 118.1, now.addingTimeInterval(-146 * 3600), "from bc1qxy...4k2m"),
            makeSeedTx(.buy, "Bought Solana", "SOL", 0.5, 94.87, now.addingTimeInterval(-9 * 86400), "via Apple Pay"),
        ]
    }

    private func makeSeedTx(_ kind: TxKind, _ title: String, _ symbol: String, _ amount: Double, _ value: Double, _ date: Date, _ note: String) -> Transaction {
        let addr = wallets.first?.address ?? "0x7a3F9c2E5b1D4a6F8e0C3b5A7d9E1f2C4b6D8e0F"
        return Transaction(
            kind: kind,
            title: title,
            symbol: symbol,
            amountCoin: amount,
            valueUSD: value,
            date: date,
            status: "Completed",
            txHash: fakeHash(),
            fromAddress: kind == .receive ? note.replacingOccurrences(of: "from ", with: "") : (kind == .buy ? note.replacingOccurrences(of: "via ", with: "") : addr),
            toAddress: kind == .receive ? addr : (kind == .send ? note.replacingOccurrences(of: "to ", with: "") : addr),
            feeUSD: kind == .send ? 0.88 : 0.0,
            note: note
        )
    }

    // MARK: - Persistence

    private func loadSnapshot() -> AppSnapshot? {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(AppSnapshot.self, from: data)
    }

    private func apply(_ s: AppSnapshot) {
        coins = s.coins
        transactions = s.transactions
        wallets = s.wallets
        activeWalletID = s.activeWalletID
        contacts = s.contacts
        currencyCode = s.currencyCode
        themeMode = s.themeMode
        language = s.language
        hideBalances = s.hideBalances
        promosDismissed = s.promosDismissed
        faceIDEnabled = s.faceIDEnabled
        passcodeEnabled = s.passcodeEnabled
        autoLock = s.autoLock
        securityScanner = s.securityScanner
        pushEnabled = s.pushEnabled
        notifySentReceive = s.notifySentReceive
        notifyProduct = s.notifyProduct
        notifyPrices = s.notifyPrices
    }

    private func persist() {
        guard loaded else { return }
        let snap = AppSnapshot(
            coins: coins,
            transactions: transactions,
            wallets: wallets,
            activeWalletID: activeWalletID,
            contacts: contacts,
            currencyCode: currencyCode,
            themeMode: themeMode,
            language: language,
            hideBalances: hideBalances,
            promosDismissed: promosDismissed,
            faceIDEnabled: faceIDEnabled,
            passcodeEnabled: passcodeEnabled,
            autoLock: autoLock,
            securityScanner: securityScanner,
            pushEnabled: pushEnabled,
            notifySentReceive: notifySentReceive,
            notifyProduct: notifyProduct,
            notifyPrices: notifyPrices
        )
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    // MARK: - Lookups

    var currency: CurrencyOption {
        currencies.first { $0.code == currencyCode } ?? currencies[0]
    }

    var activeWallet: WalletAccount {
        wallets.first { $0.id == activeWalletID } ?? wallets.first ?? WalletAccount(name: "Main wallet", address: "0x7a3F9c2E5b1D4a6F8e0C3b5A7d9E1f2C4b6D8e0F", isWatchOnly: false)
    }

    var totalUSD: Double {
        coins.reduce(0) { $0 + $1.valueUSD }
    }

    var portfolio: [Coin] {
        coins.filter { $0.holding > 0 }.sorted { $0.valueUSD > $1.valueUSD }
    }

    var unreadCount: Int {
        notifications.filter { !$0.isRead }.count
    }

    func coin(_ symbol: String) -> Coin? {
        coins.first { $0.symbol == symbol }
    }

    func price(_ symbol: String) -> Double {
        coin(symbol)?.price ?? 0
    }

    func payment(_ id: String) -> PaymentMethod {
        paymentMethods.first { $0.id == id } ?? paymentMethods[0]
    }

    func payout(_ id: String) -> PaymentMethod {
        payoutMethods.first { $0.id == id } ?? payoutMethods[0]
    }

    // MARK: - Formatting

    func number(_ v: Double, decimals: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = decimals
        f.maximumFractionDigits = decimals
        f.groupingSeparator = ","
        f.decimalSeparator = "."
        f.usesGroupingSeparator = true
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: NSNumber(value: v)) ?? String(format: "%.\(decimals)f", v)
    }

    private func trimDecimals(_ v: Double, maxDecimals: Int) -> String {
        var s = String(format: "%.\(maxDecimals)f", v)
        while s.hasSuffix("0") && s.contains(".") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        return s
    }

    func formatFiatValue(_ localValue: Double, currency c: CurrencyOption) -> String {
        let sign = localValue < 0 ? "-" : ""
        let body = number(abs(localValue), decimals: c.decimals)
        return c.symbolAfter ? "\(sign)\(body) \(c.symbol)" : "\(sign)\(c.symbol)\(body)"
    }

    func fiat(_ usd: Double, hideable: Bool = false) -> String {
        if hideable && hideBalances { return "••••••" }
        return formatFiatValue(usd * currency.rate, currency: currency)
    }

    var fiatSymbol: String { currency.symbol }

    func localAmount(_ usd: Double) -> Double {
        usd * currency.rate
    }

    func toUSD(_ local: Double) -> Double {
        local / currency.rate
    }

    func shortFiat(_ usd: Double) -> String {
        let c = currency
        let v = usd * c.rate
        let whole = abs(v.rounded() - v) < 0.005
        let body = number(v, decimals: whole ? 0 : c.decimals)
        return c.symbolAfter ? "\(body) \(c.symbol)" : "\(c.symbol)\(body)"
    }

    func priceString(_ usd: Double) -> String {
        let c = currency
        let v = usd * c.rate
        let decimals: Int
        if v >= 1 { decimals = max(2, c.decimals) }
        else if v >= 0.01 { decimals = 4 }
        else if v >= 0.0001 { decimals = 6 }
        else { decimals = 8 }
        return formatFiatValue(usd * c.rate, currency: CurrencyOption(code: c.code, name: c.name, symbol: c.symbol, flag: c.flag, rate: c.rate, decimals: decimals, symbolAfter: c.symbolAfter))
    }

    func formatCrypto(_ amount: Double) -> String {
        if amount == 0 { return "0" }
        var s = String(format: "%.8f", amount)
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        let parts = s.split(separator: ".", maxSplits: 1).map(String.init)
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = ","
        f.usesGroupingSeparator = true
        f.locale = Locale(identifier: "en_US_POSIX")
        let intPart = Int(parts[0]) ?? 0
        let grouped = f.string(from: NSNumber(value: intPart)) ?? parts[0]
        if parts.count > 1 { return grouped + "." + parts[1] }
        return grouped
    }

    func cryptoAmount(_ amount: Double, symbol: String) -> String {
        "\(formatCrypto(amount)) \(symbol)"
    }

    func formatRate(_ v: Double) -> String {
        let decimals: Int = v >= 100 ? 2 : (v >= 1 ? 2 : 4)
        let s = trimDecimals(v, maxDecimals: decimals)
        // add grouping to integer part
        let parts = s.split(separator: ".", maxSplits: 1).map(String.init)
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = ","
        f.usesGroupingSeparator = true
        f.locale = Locale(identifier: "en_US_POSIX")
        let intPart = Int(parts[0]) ?? 0
        let grouped = f.string(from: NSNumber(value: intPart)) ?? parts[0]
        return parts.count > 1 ? grouped + "." + parts[1] : grouped
    }

    func inputString(local value: Double) -> String {
        String(format: "%.\(currency.decimals)f", value)
    }

    func percentString(_ change: Double) -> String {
        let sign = change > 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", change))%"
    }

    func shortAddress(_ address: String) -> String {
        guard address.count > 16 else { return address }
        return "\(address.prefix(6))...\(address.suffix(4))"
    }

    func dateString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        if Calendar.current.isDateInToday(date) {
            f.dateFormat = "HH:mm"
            return "Today, \(f.string(from: date))"
        }
        if Calendar.current.isDateInYesterday(date) {
            f.dateFormat = "HH:mm"
            return "Yesterday, \(f.string(from: date))"
        }
        f.dateFormat = "MMM d, yyyy HH:mm"
        return f.string(from: date)
    }

    // MARK: - Mutations

    func fakeHash() -> String {
        let hex = "0123456789abcdef"
        let chars = (0..<64).map { _ in hex.randomElement() ?? "0" }
        return "0x" + String(chars)
    }

    func showToast(_ text: String) {
        toastWork?.cancel()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            toast = ToastMessage(text: text)
        }
        let work = DispatchWorkItem { [weak self] in
            withAnimation(.easeOut(duration: 0.2)) {
                self?.toast = nil
            }
        }
        toastWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2, execute: work)
    }

    @discardableResult
    func buy(symbol: String, spendLocal: Double, paymentId: String) -> Transaction? {
        guard let idx = coins.firstIndex(where: { $0.symbol == symbol }) else { return nil }
        let usd = toUSD(spendLocal)
        guard usd > 0 else { return nil }
        let method = payment(paymentId)
        let qty = usd / coins[idx].price
        coins[idx].holding += qty
        let tx = Transaction(
            kind: .buy,
            title: "Bought \(coins[idx].name)",
            symbol: symbol,
            amountCoin: qty,
            valueUSD: usd,
            date: Date(),
            status: "Completed",
            txHash: fakeHash(),
            fromAddress: method.name,
            toAddress: activeWallet.address,
            feeUSD: 0,
            note: "via \(method.name)"
        )
        transactions.insert(tx, at: 0)
        persist()
        return tx
    }

    @discardableResult
    func sell(symbol: String, receiveLocal: Double, methodId: String) -> Transaction? {
        guard let idx = coins.firstIndex(where: { $0.symbol == symbol }) else { return nil }
        let usd = toUSD(receiveLocal)
        guard usd > 0 else { return nil }
        let qty = usd / coins[idx].price
        guard qty <= coins[idx].holding + 0.0000001 else { return nil }
        coins[idx].holding = max(0, coins[idx].holding - qty)
        let method = payout(methodId)
        let tx = Transaction(
            kind: .sell,
            title: "Sold \(coins[idx].name)",
            symbol: symbol,
            amountCoin: qty,
            valueUSD: usd,
            date: Date(),
            status: "Completed",
            txHash: fakeHash(),
            fromAddress: activeWallet.address,
            toAddress: method.name,
            feeUSD: 0,
            note: "payout to \(method.name)"
        )
        transactions.insert(tx, at: 0)
        persist()
        return tx
    }

    @discardableResult
    func send(symbol: String, amount: Double, to address: String, feeUSD: Double) -> Transaction? {
        guard let idx = coins.firstIndex(where: { $0.symbol == symbol }) else { return nil }
        guard amount > 0, amount <= coins[idx].holding + 0.0000001 else { return nil }
        coins[idx].holding = max(0, coins[idx].holding - amount)
        let tx = Transaction(
            kind: .send,
            title: "Sent \(coins[idx].name)",
            symbol: symbol,
            amountCoin: amount,
            valueUSD: amount * coins[idx].price,
            date: Date(),
            status: "Completed",
            txHash: fakeHash(),
            fromAddress: activeWallet.address,
            toAddress: address,
            feeUSD: feeUSD,
            note: "to \(shortAddress(address))"
        )
        transactions.insert(tx, at: 0)
        persist()
        return tx
    }

    @discardableResult
    func swap(from paySymbol: String, to getSymbol: String, payAmount: Double) -> Transaction? {
        guard paySymbol != getSymbol else { return nil }
        guard let payIdx = coins.firstIndex(where: { $0.symbol == paySymbol }),
              let getIdx = coins.firstIndex(where: { $0.symbol == getSymbol }) else { return nil }
        guard payAmount > 0, payAmount <= coins[payIdx].holding + 0.0000001 else { return nil }
        let payUSD = payAmount * coins[payIdx].price
        let receive = payUSD / coins[getIdx].price
        coins[payIdx].holding = max(0, coins[payIdx].holding - payAmount)
        coins[getIdx].holding += receive
        let tx = Transaction(
            kind: .swap,
            title: "Swapped \(paySymbol) to \(getSymbol)",
            symbol: getSymbol,
            amountCoin: receive,
            valueUSD: payUSD,
            date: Date(),
            status: "Completed",
            txHash: fakeHash(),
            fromAddress: activeWallet.address,
            toAddress: activeWallet.address,
            feeUSD: 0,
            note: "Swapped \(formatCrypto(payAmount)) \(paySymbol) to \(formatCrypto(receive)) \(getSymbol)"
        )
        transactions.insert(tx, at: 0)
        persist()
        return tx
    }

    @discardableResult
    func addWallet(name: String, watchOnly: Bool) -> WalletAccount {
        let hex = "0123456789abcdef"
        let addr = "0x" + String((0..<40).map { _ in hex.randomElement() ?? "0" })
        let w = WalletAccount(name: name, address: addr, isWatchOnly: watchOnly)
        wallets.append(w)
        persist()
        return w
    }

    func selectWallet(_ id: UUID) {
        activeWalletID = id
        persist()
    }

    func addContact(name: String, address: String) {
        contacts.append(Contact(name: name, address: address.trimmingCharacters(in: .whitespacesAndNewlines)))
        persist()
    }

    func removeContact(_ contact: Contact) {
        contacts.removeAll { $0.id == contact.id }
        persist()
    }

    func clearBrowserCache() {
        URLCache.shared.removeAllCachedResponses()
        showToast("Browsing data cleared")
    }

    func markAllNotificationsRead() {
        for i in notifications.indices {
            notifications[i].isRead = true
        }
    }

    func resetDemo() {
        UserDefaults.standard.removeObject(forKey: storageKey)
        currencyCode = "USD"
        themeMode = .system
        language = "English"
        hideBalances = false
        promosDismissed = false
        faceIDEnabled = true
        passcodeEnabled = true
        autoLock = "Immediate"
        securityScanner = true
        pushEnabled = true
        notifySentReceive = true
        notifyProduct = false
        notifyPrices = true
        seed()
        notifications = AppNotification.samples
        persist()
    }
}
