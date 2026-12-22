import SwiftUI

struct DiscoverView: View {
    @EnvironmentObject var app: AppState
    @State private var search = ""
    @State private var category = "All"
    @State private var selected: DappItem?

    private var categories: [String] {
        ["All"] + Array(Set(DappItem.samples.map { $0.category })).sorted()
    }

    private var results: [DappItem] {
        var list = DappItem.samples
        if category != "All" {
            list = list.filter { $0.category == category }
        }
        let q = search.trimmingCharacters(in: .whitespaces).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.name.lowercased().contains(q) || $0.domain.lowercased().contains(q) || $0.category.lowercased().contains(q)
            }
        }
        return list
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HeaderBar(title: "Discover")
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        SearchBar(text: $search, placeholder: "Search dApps or websites")

                        featuredBanner

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(categories, id: \.self) { cat in
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.18)) {
                                            category = cat
                                        }
                                    } label: {
                                        Text(cat)
                                            .font(.inter(13, .semibold))
                                            .foregroundStyle(category == cat ? Color.white : Color.textPrimary)
                                            .padding(.horizontal, 14)
                                            .frame(height: 34)
                                            .background(category == cat ? Color.primaryButton : Color.surface)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(PressableButtonStyle())
                                }
                            }
                        }

                        if results.isEmpty {
                            EmptyStateView(title: "No dApps found", subtitle: "Try another search or category.")
                        } else {
                            VStack(spacing: 0) {
                                ForEach(results) { dapp in
                                    Button {
                                        selected = dapp
                                    } label: {
                                        dappRow(dapp)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Text("Discover is a simulated directory. Connecting a dApp below only plays a mock animation — no wallet connection is made.")
                            .font(.inter(11))
                            .foregroundStyle(Color.textTertiary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    .padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.immediately)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(item: $selected) { dapp in
            DappConnectSheet(dapp: dapp)
                .presentationDetents([.height(540), .large])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
    }

    private var featuredBanner: some View {
        Button {
            if let dapp = DappItem.samples.first(where: { $0.id == "trustpredict" }) {
                selected = dapp
            }
        } label: {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(LinearGradient(colors: [Color.trustBlue, Color.trustCyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                // decorative circles
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 130, height: 130)
                    .offset(x: 250, y: -40)
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 90, height: 90)
                    .offset(x: 300, y: 40)
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("PREDICTIONS")
                            .font(.inter(10, .semibold))
                            .foregroundStyle(Color.white.opacity(0.8))
                            .tracking(1.2)
                        Text("Trade on real-world events")
                            .font(.inter(18, .semibold))
                            .foregroundStyle(Color.white)
                            .multilineTextAlignment(.leading)
                        HStack(spacing: 4) {
                            Text("Explore now")
                                .font(.inter(13, .semibold))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 11, weight: .bold))
                        }
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 12)
                        .frame(height: 30)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Capsule())
                        .padding(.top, 2)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                        .padding(.trailing, 6)
                }
                .padding(16)
            }
            .frame(height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func dappRow(_ dapp: DappItem) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(hex: dapp.color).opacity(0.16))
                    .frame(width: 44, height: 44)
                Text(dapp.letter)
                    .font(.inter(17, .semibold))
                    .foregroundStyle(Color(hex: dapp.color))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(dapp.name)
                    .font(.inter(15, .semibold))
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(Color.textTertiary)
                    Text(dapp.domain)
                        .font(.inter(12))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 6)
            Text(dapp.category)
                .font(.inter(11, .semibold))
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.surface)
                .clipShape(Capsule())
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

struct DappConnectSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let dapp: DappItem

    @State private var connecting = false
    @State private var connected = false

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: connected ? "Connected" : "Connect dApp")
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Color(hex: dapp.color).opacity(0.16))
                            .frame(width: 76, height: 76)
                        Text(dapp.letter)
                            .font(.inter(30, .semibold))
                            .foregroundStyle(Color(hex: dapp.color))
                    }
                    .padding(.top, 6)

                    VStack(spacing: 4) {
                        Text(dapp.name)
                            .font(.inter(20, .semibold))
                            .foregroundStyle(Color.textPrimary)
                        HStack(spacing: 4) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(Color.textTertiary)
                            Text(dapp.domain)
                                .font(.inter(13))
                                .foregroundStyle(Color.textSecondary)
                        }
                    }

                    Text(dapp.description)
                        .font(.inter(13))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)

                    if connected {
                        VStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(Color.positiveTint)
                                    .frame(width: 54, height: 54)
                                Image(systemName: "checkmark")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundStyle(Color.positive)
                            }
                            Text("Connected to \(dapp.name)")
                                .font(.inter(15, .semibold))
                                .foregroundStyle(Color.textPrimary)
                            Text("Simulated connection with \(app.shortAddress(app.activeWallet.address)). No data was shared.")
                                .font(.inter(12))
                                .foregroundStyle(Color.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 16)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .cardStyle(16)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("This site would be able to:")
                                .font(.inter(12, .semibold))
                                .foregroundStyle(Color.textSecondary)
                                .padding(.bottom, 6)
                            permissionRow("eye.fill", "See your wallet address")
                            Divider().opacity(0.6)
                            permissionRow("arrow.left.arrow.right", "Request transaction approvals")
                            Divider().opacity(0.6)
                            permissionRow("chart.bar.fill", "Read your public balances")
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .cardStyle(16)

                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.shield.fill")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Color(hex: "#D97706"))
                            Text("Demo only — nothing is actually connected or signed.")
                                .font(.inter(11, .medium))
                                .foregroundStyle(Color.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(hex: "#F59E0B").opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 14)
            }

            VStack(spacing: 10) {
                if connected {
                    PrimaryButton(title: "Done") {
                        dismiss()
                    }
                } else {
                    PrimaryButton(title: connecting ? "Connecting…" : "Connect", enabled: !connecting) {
                        connect()
                    }
                    SecondaryButton(title: "Cancel") {
                        dismiss()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 14)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    private func permissionRow(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.primaryButton)
                .frame(width: 22)
            Text(text)
                .font(.inter(13, .medium))
                .foregroundStyle(Color.textPrimary)
            Spacer()
        }
        .padding(.vertical, 9)
    }

    private func connect() {
        connecting = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            connecting = false
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                connected = true
            }
            app.showToast("Connected to \(dapp.name) (mock)")
        }
    }
}
