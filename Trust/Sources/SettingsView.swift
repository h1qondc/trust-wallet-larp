import SwiftUI

// MARK: - Shared setting row pieces

struct SettingsIconBox: View {
    let icon: String
    var tint: Color = Color.textPrimary

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.surface2)
                .frame(width: 32, height: 32)
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(tint)
        }
    }
}

struct SettingsValueRow: View {
    let icon: String
    var tint: Color = Color.textPrimary
    let title: String
    var detail: String? = nil
    var showChevron: Bool = true

    var body: some View {
        HStack(spacing: 12) {
            SettingsIconBox(icon: icon, tint: tint)
            Text(title)
                .font(.inter(15, .medium))
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
            Spacer(minLength: 8)
            if let detail {
                Text(detail)
                    .font(.inter(14))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
            }
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.textTertiary)
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }
}

struct SettingsToggleRow: View {
    let icon: String
    var tint: Color = Color.textPrimary
    let title: String
    @Binding var isOn: Bool
    var disabled: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            SettingsIconBox(icon: icon, tint: tint)
            Text(title)
                .font(.inter(15, .medium))
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
            Spacer(minLength: 8)
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Color.primaryButton)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .opacity(disabled ? 0.45 : 1)
        .disabled(disabled)
    }
}

struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.separator)
            .frame(height: 1)
            .padding(.leading, 58)
    }
}

// MARK: - Settings

struct SettingsView: View {
    @EnvironmentObject var app: AppState

    @State private var showCurrency = false
    @State private var showLanguage = false
    @State private var showTheme = false
    @State private var showResetConfirm = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HeaderBar(title: "Settings")
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        profileLink
                        generalSection
                        walletsSection
                        securitySection
                        notificationsSection
                        browserSection
                        supportSection
                        footer
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    .padding(.bottom, 30)
                }
            }
            .background(Color.appBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $showCurrency) {
            CurrencyPickerSheet(selected: $app.currencyCode)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .sheet(isPresented: $showLanguage) {
            LanguagePickerSheet(selected: $app.language)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .sheet(isPresented: $showTheme) {
            ThemePickerSheet()
                .presentationDetents([.height(400)])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
        .confirmationDialog("Reset demo data?", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("Reset Everything", role: .destructive) {
                app.resetDemo()
                app.showToast("Demo data reset")
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Balances, transactions, wallets, contacts and settings return to their initial mock values.")
        }
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .cardStyle(18)
    }

    // MARK: - Profile

    private var profileLink: some View {
        NavigationLink {
            WalletManagerView()
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: [Color.trustBlue, Color.trustCyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 50, height: 50)
                    Image(systemName: "wallet.pass.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(app.activeWallet.name)
                        .font(.inter(17, .semibold))
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                    Text("\(app.wallets.count) wallets · \(app.shortAddress(app.activeWallet.address))")
                        .font(.inter(12))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 6)
                Text(app.fiat(app.totalUSD, hideable: true))
                    .font(.inter(14, .semibold))
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.textTertiary)
            }
            .padding(14)
            .cardStyle(18)
        }
        .buttonStyle(.plain)
    }

    // MARK: - General

    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: "General")
            card {
                Button {
                    showCurrency = true
                } label: {
                    SettingsValueRow(
                        icon: "dollarsign.circle.fill",
                        tint: Color(hex: "#0FA36B"),
                        title: "Currency",
                        detail: "\(app.currency.flag) \(app.currency.code)"
                    )
                }
                .buttonStyle(.plain)
                SettingsDivider()
                Button {
                    showLanguage = true
                } label: {
                    SettingsValueRow(
                        icon: "globe",
                        tint: Color.trustCyan,
                        title: "Language",
                        detail: app.language
                    )
                }
                .buttonStyle(.plain)
                SettingsDivider()
                Button {
                    showTheme = true
                } label: {
                    SettingsValueRow(
                        icon: app.themeMode == .dark ? "moon.fill" : "circle.lefthalf.filled",
                        tint: Color(hex: "#7B2BF9"),
                        title: "Theme",
                        detail: app.themeMode.label
                    )
                }
                .buttonStyle(.plain)
                SettingsDivider()
                SettingsToggleRow(
                    icon: "eye.slash.fill",
                    tint: Color.textPrimary,
                    title: "Hide balances",
                    isOn: $app.hideBalances
                )
            }
        }
    }

    // MARK: - Wallets

    private var walletsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: "Wallets")
            card {
                NavigationLink {
                    WalletManagerView()
                } label: {
                    SettingsValueRow(
                        icon: "wallet.pass.fill",
                        tint: Color.primaryButton,
                        title: "Wallets",
                        detail: "\(app.wallets.count)"
                    )
                }
                .buttonStyle(.plain)
                SettingsDivider()
                NavigationLink {
                    AddressBookView()
                } label: {
                    SettingsValueRow(
                        icon: "person.2.fill",
                        tint: Color(hex: "#D97706"),
                        title: "Address Book",
                        detail: "\(app.contacts.count) contacts"
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Security

    private var securitySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: "Security")
            card {
                SettingsToggleRow(
                    icon: "faceid",
                    tint: Color.primaryButton,
                    title: "Face ID",
                    isOn: $app.faceIDEnabled
                )
                SettingsDivider()
                SettingsToggleRow(
                    icon: "lock.fill",
                    tint: Color.textPrimary,
                    title: "Passcode",
                    isOn: $app.passcodeEnabled
                )
                SettingsDivider()
                HStack(spacing: 12) {
                    SettingsIconBox(icon: "timer", tint: Color.textPrimary)
                    Text("Auto-Lock")
                        .font(.inter(15, .medium))
                        .foregroundStyle(Color.textPrimary)
                    Spacer(minLength: 8)
                    Menu {
                        ForEach(app.autoLockOptions, id: \.self) { option in
                            Button {
                                app.autoLock = option
                            } label: {
                                if option == app.autoLock {
                                    Label(option, systemImage: "checkmark")
                                } else {
                                    Text(option)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Text(app.autoLock)
                                .font(.inter(14))
                                .foregroundStyle(Color.textSecondary)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Color.textTertiary)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .frame(minHeight: 52)
                SettingsDivider()
                SettingsToggleRow(
                    icon: "checkmark.shield.fill",
                    tint: Color.positive,
                    title: "Security scanner",
                    isOn: $app.securityScanner
                )
            }
            Text("Security options are visual only in this recreation — no device authentication is requested.")
                .font(.inter(11))
                .foregroundStyle(Color.textTertiary)
                .padding(.horizontal, 4)
        }
    }

    // MARK: - Notifications

    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: "Notifications")
            card {
                SettingsToggleRow(
                    icon: "bell.fill",
                    tint: Color(hex: "#D97706"),
                    title: "Push notifications",
                    isOn: $app.pushEnabled
                )
                SettingsDivider()
                SettingsToggleRow(
                    icon: "arrow.up.arrow.down",
                    tint: Color.trustCyan,
                    title: "Sent & received",
                    isOn: $app.notifySentReceive,
                    disabled: !app.pushEnabled
                )
                SettingsDivider()
                SettingsToggleRow(
                    icon: "megaphone.fill",
                    tint: Color(hex: "#7B2BF9"),
                    title: "Product updates",
                    isOn: $app.notifyProduct,
                    disabled: !app.pushEnabled
                )
                SettingsDivider()
                SettingsToggleRow(
                    icon: "chart.line.uptrend.xyaxis",
                    tint: Color.positive,
                    title: "Price alerts",
                    isOn: $app.notifyPrices,
                    disabled: !app.pushEnabled
                )
            }
        }
    }

    // MARK: - Browser

    private var browserSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: "Browser")
            card {
                Button {
                    app.clearBrowserCache()
                } label: {
                    SettingsValueRow(
                        icon: "safari.fill",
                        tint: Color.trustCyan,
                        title: "Clear Browser Cache",
                        showChevron: false
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Support

    private var supportSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: "Support")
            card {
                Button {
                    app.showToast("Thanks for the 5 stars (demo)")
                } label: {
                    SettingsValueRow(
                        icon: "star.fill",
                        tint: Color(hex: "#F59E0B"),
                        title: "Rate Trust Wallet",
                        showChevron: false
                    )
                }
                .buttonStyle(.plain)
                SettingsDivider()
                ShareLink(item: "Check out Trust Wallet — I'm trying a UI recreation shell with mock data.") {
                    SettingsValueRow(
                        icon: "square.and.arrow.up",
                        tint: Color(hex: "#7B2BF9"),
                        title: "Share Trust Wallet",
                        showChevron: false
                    )
                }
                .buttonStyle(.plain)
                SettingsDivider()
                NavigationLink {
                    AboutView()
                } label: {
                    SettingsValueRow(
                        icon: "info.circle.fill",
                        tint: Color.textSecondary,
                        title: "About",
                        detail: "26.47.17"
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Footer

    private var footer: some View {
        VStack(spacing: 10) {
            Button {
                showResetConfirm = true
            } label: {
                Text("Reset Demo Data")
                    .font(.inter(14, .semibold))
                    .foregroundStyle(Color.negative)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.negative.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(PressableButtonStyle())

            Text("Trust UI Shell · v26.47.17 (1773015005)")
                .font(.inter(12, .medium))
                .foregroundStyle(Color.textSecondary)
            Text("Unofficial UI recreation for demonstration only. No real wallet, seed phrase, private keys, or transactions are created.")
                .font(.inter(11))
                .foregroundStyle(Color.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .padding(.top, 4)
    }
}

// MARK: - Language picker

struct LanguagePickerSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    @Binding var selected: String
    @State private var search = ""

    private var results: [LanguageOption] {
        let q = search.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty { return app.languages }
        return app.languages.filter { $0.name.lowercased().contains(q) || $0.code.lowercased().contains(q) }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Language")
            SearchBar(text: $search, placeholder: "Search language")
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(results) { lang in
                        Button {
                            selected = lang.name
                            app.language = lang.name
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Text(lang.flag).font(.system(size: 24))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lang.name)
                                        .font(.inter(15, .medium))
                                        .foregroundStyle(Color.textPrimary)
                                    Text(lang.code)
                                        .font(.inter(12))
                                        .foregroundStyle(Color.textSecondary)
                                }
                                Spacer()
                                if lang.name == selected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(Color.primaryButton)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    Text("Language selection is saved for the demo. Interface copy remains in English.")
                        .font(.inter(11))
                        .foregroundStyle(Color.textTertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                        .padding(.top, 14)
                        .padding(.bottom, 24)
                }
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }
}

// MARK: - Theme picker

struct ThemePickerSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Theme")
            VStack(spacing: 10) {
                ForEach(ThemeMode.allCases) { mode in
                    Button {
                        app.themeMode = mode
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.surface2)
                                    .frame(width: 42, height: 42)
                                Image(systemName: icon(for: mode))
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(Color.textPrimary)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(mode.label)
                                    .font(.inter(15, .semibold))
                                    .foregroundStyle(Color.textPrimary)
                                Text(subtitle(for: mode))
                                    .font(.inter(12))
                                    .foregroundStyle(Color.textSecondary)
                            }
                            Spacer()
                            Image(systemName: app.themeMode == mode ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(app.themeMode == mode ? Color.primaryButton : Color.textTertiary)
                        }
                        .padding(12)
                        .background(app.themeMode == mode ? Color.trustBlue.opacity(0.07) : Color.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(app.themeMode == mode ? Color.primaryButton : Color.clear, lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
                PrimaryButton(title: "Done") {
                    dismiss()
                }
                .padding(.bottom, 10)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    private func icon(for mode: ThemeMode) -> String {
        switch mode {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }

    private func subtitle(for mode: ThemeMode) -> String {
        switch mode {
        case .system: return "Match your device appearance"
        case .light: return "Always use the light look"
        case .dark: return "Always use the dark look"
        }
    }
}

// MARK: - Wallet manager

struct WalletManagerView: View {
    @EnvironmentObject var app: AppState
    @State private var showAdd = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                SectionTitle(text: "Your Wallets")
                VStack(spacing: 0) {
                    ForEach(app.wallets) { wallet in
                        HStack(spacing: 12) {
                            SettingsIconBox(
                                icon: wallet.isWatchOnly ? "eye.fill" : "wallet.pass.fill",
                                tint: wallet.isWatchOnly ? Color.textSecondary : Color.primaryButton
                            )
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(wallet.name)
                                        .font(.inter(15, .semibold))
                                        .foregroundStyle(Color.textPrimary)
                                        .lineLimit(1)
                                    if wallet.isWatchOnly {
                                        Text("Watch-only")
                                            .font(.inter(10, .semibold))
                                            .foregroundStyle(Color.textSecondary)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.surface2)
                                            .clipShape(Capsule())
                                    }
                                }
                                Text(wallet.address)
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(Color.textSecondary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                            }
                            Spacer(minLength: 8)
                            if wallet.id == app.activeWalletID {
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 13, weight: .semibold))
                                    Text("Active")
                                        .font(.inter(12, .semibold))
                                }
                                .foregroundStyle(Color.positive)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .background(Color.positiveTint)
                                .clipShape(Capsule())
                            } else {
                                Button {
                                    app.selectWallet(wallet.id)
                                    app.showToast("Switched to \(wallet.name)")
                                } label: {
                                    Text("Use")
                                        .font(.inter(12, .semibold))
                                        .foregroundStyle(Color.primaryButton)
                                        .padding(.horizontal, 12)
                                        .frame(height: 30)
                                        .background(Color.trustBlue.opacity(0.08))
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(PressableButtonStyle())
                            }
                        }
                        .padding(.horizontal, 14)
                        .frame(minHeight: 64)
                        if wallet.id != app.wallets.last?.id {
                            SettingsDivider()
                        }
                    }
                }
                .cardStyle(18)

                PrimaryButton(title: "Add Wallet") {
                    showAdd = true
                }

                Text("Wallets in this demo use locally generated mock addresses. No keys, seed phrases, or real accounts exist.")
                    .font(.inter(11))
                    .foregroundStyle(Color.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 10)
                    .padding(.top, 2)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Wallets")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.appBackground, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .sheet(isPresented: $showAdd) {
            AddWalletSheet()
                .presentationDetents([.height(400)])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
    }
}

// MARK: - About

struct AboutView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                Image("BrandLogo")
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 84, height: 84)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: Color.black.opacity(0.08), radius: 10, y: 4)
                    .padding(.top, 10)

                VStack(spacing: 4) {
                    Text("Trust")
                        .font(.inter(24, .semibold))
                        .foregroundStyle(Color.textPrimary)
                    Text("Version 26.47.17 (1773015005)")
                        .font(.inter(13))
                        .foregroundStyle(Color.textSecondary)
                }

                Text("UI RECREATION SHELL")
                    .font(.inter(10, .semibold))
                    .foregroundStyle(Color.primaryButton)
                    .tracking(1.0)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.trustBlue.opacity(0.08))
                    .clipShape(Capsule())

                VStack(alignment: .leading, spacing: 10) {
                    Text("What is this?")
                        .font(.inter(15, .semibold))
                        .foregroundStyle(Color.textPrimary)
                    Text("This is an unofficial, non-functional recreation of the Trust Wallet iOS interface built for design and demo purposes. It reproduces the look and feel of the home screen, asset details, Buy, Sell, Swap, Send, Receive, History, Discover and Settings flows.")
                        .font(.inter(13))
                        .foregroundStyle(Color.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Divider().opacity(0.6)
                    bullet("No real wallet is created and no seed phrase or private keys exist.")
                    bullet("All balances, addresses, prices, NFTs and transactions are fake mock data.")
                    bullet("Buy, Sell, Swap, Send and Receive only update local demo state.")
                    bullet("dApp connections and the QR scanner are simulated visuals.")
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle(18)

                VStack(spacing: 0) {
                    Button {
                        app.showToast("Links are disabled in this demo")
                    } label: {
                        SettingsValueRow(icon: "hand.raised.fill", tint: Color.textSecondary, title: "Privacy Policy")
                    }
                    .buttonStyle(.plain)
                    SettingsDivider()
                    Button {
                        app.showToast("Links are disabled in this demo")
                    } label: {
                        SettingsValueRow(icon: "doc.text.fill", tint: Color.textSecondary, title: "Terms of Service")
                    }
                    .buttonStyle(.plain)
                }
                .cardStyle(18)

                Text("Assets such as fonts, coin logos, animations and the app icon belong to their respective owners.")
                    .font(.inter(11))
                    .foregroundStyle(Color.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 28)
            }
            .padding(.horizontal, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.appBackground, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.primaryButton)
                .padding(.top, 1)
            Text(text)
                .font(.inter(13))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
