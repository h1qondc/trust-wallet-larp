import SwiftUI
import UIKit

// MARK: - Wallet switcher

struct WalletSwitcherSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var showAdd = false

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Wallets")
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(app.wallets) { wallet in
                        Button {
                            app.selectWallet(wallet.id)
                            app.showToast("Switched to \(wallet.name)")
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(LinearGradient(colors: [Color.trustBlue, Color.trustCyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: wallet.isWatchOnly ? "eye.fill" : "wallet.pass.fill")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(Color.white)
                                }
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
                                    Text(app.shortAddress(wallet.address))
                                        .font(.inter(12))
                                        .foregroundStyle(Color.textSecondary)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 8)
                                if wallet.id == app.activeWalletID {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundStyle(Color.primaryButton)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Divider().opacity(0.6).padding(.leading, 72)
                    }
                }
                .padding(.bottom, 8)

                Button {
                    UIPasteboard.general.string = app.activeWallet.address
                    app.showToast("Wallet address copied")
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.textPrimary)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Copy wallet address")
                                .font(.inter(14, .medium))
                                .foregroundStyle(Color.textPrimary)
                            Text(app.activeWallet.address)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(Color.textSecondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .cardStyle(14)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.bottom, 14)

                Text("Demo wallets only. Addresses are generated locally and hold no real funds.")
                    .font(.inter(11))
                    .foregroundStyle(Color.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
            }

            PrimaryButton(title: "Add Wallet") {
                showAdd = true
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 14)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .sheet(isPresented: $showAdd) {
            AddWalletSheet()
                .presentationDetents([.height(400)])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
    }
}

struct AddWalletSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var watchOnly = false

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Add Wallet")
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Wallet name")
                        .font(.inter(12, .semibold))
                        .foregroundStyle(Color.textSecondary)
                    TextField("e.g. Savings", text: $name)
                        .font(.inter(15))
                        .foregroundStyle(Color.textPrimary)
                        .padding(.horizontal, 12)
                        .frame(height: 48)
                        .background(Color.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.surface)
                            .frame(width: 34, height: 34)
                        Image(systemName: "eye.fill")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.textPrimary)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Watch-only wallet")
                            .font(.inter(15, .medium))
                            .foregroundStyle(Color.textPrimary)
                        Text("Track an address without spending")
                            .font(.inter(12))
                            .foregroundStyle(Color.textSecondary)
                    }
                    Spacer()
                    Toggle("", isOn: $watchOnly)
                        .labelsHidden()
                        .tint(Color.primaryButton)
                }
                .padding(.horizontal, 12)
                .frame(height: 58)
                .cardStyle(14)

                Text("Creates a demo wallet with a random mock address. No seed phrase, private keys, or real wallet are generated.")
                    .font(.inter(12))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                PrimaryButton(title: "Create Wallet", enabled: !trimmedName.isEmpty) {
                    let w = app.addWallet(name: trimmedName, watchOnly: watchOnly)
                    app.selectWallet(w.id)
                    app.showToast("\(w.name) added")
                    dismiss()
                }
                .padding(.bottom, 10)
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }
}

// MARK: - Address book

struct AddressBookView: View {
    @EnvironmentObject var app: AppState
    @State private var showAdd = false

    var body: some View {
        VStack(spacing: 0) {
            if app.contacts.isEmpty {
                ScrollView {
                    EmptyStateView(
                        title: "No contacts yet",
                        subtitle: "Save wallet addresses you send to often for quicker mock transfers."
                    )
                    .padding(.top, 36)
                }
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(app.contacts) { contact in
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient(colors: [Color.trustBlue.opacity(0.85), Color.trustCyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 40, height: 40)
                                    Text(String(contact.name.prefix(1)).uppercased())
                                        .font(.inter(16, .semibold))
                                        .foregroundStyle(Color.white)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(contact.name)
                                        .font(.inter(15, .semibold))
                                        .foregroundStyle(Color.textPrimary)
                                        .lineLimit(1)
                                    Text(app.shortAddress(contact.address))
                                        .font(.inter(12))
                                        .foregroundStyle(Color.textSecondary)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 8)
                                Button {
                                    UIPasteboard.general.string = contact.address
                                    app.showToast("Address copied")
                                } label: {
                                    Image(systemName: "doc.on.doc")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(Color.textPrimary)
                                        .frame(width: 34, height: 34)
                                        .background(Color.surface)
                                        .clipShape(Circle())
                                }
                                .buttonStyle(PressableButtonStyle())
                                Button {
                                    withAnimation(.easeOut(duration: 0.2)) {
                                        app.removeContact(contact)
                                    }
                                    app.showToast("Contact removed")
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(Color.negative)
                                        .frame(width: 34, height: 34)
                                        .background(Color.negative.opacity(0.09))
                                        .clipShape(Circle())
                                }
                                .buttonStyle(PressableButtonStyle())
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                            Divider().opacity(0.6).padding(.leading, 68)
                        }
                    }
                    .padding(.top, 4)

                    Text("Contacts are stored only on this device for the demo.")
                        .font(.inter(11))
                        .foregroundStyle(Color.textTertiary)
                        .padding(.top, 18)
                        .padding(.bottom, 28)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Address Book")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.primaryButton)
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            AddContactSheet()
                .presentationDetents([.height(360)])
                .presentationDragIndicator(.hidden)
                .themed(app)
        }
    }
}

struct AddContactSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var address = ""

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedAddress: String {
        address.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var valid: Bool {
        !trimmedName.isEmpty && trimmedAddress.count >= 16
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "New Contact")
            VStack(alignment: .leading, spacing: 12) {
                labeledField("Name", placeholder: "e.g. Alex", text: $name)
                labeledField("Wallet address", placeholder: "0x… or bc1…", text: $address)
                Spacer(minLength: 0)
                PrimaryButton(title: "Save Contact", enabled: valid) {
                    app.addContact(name: trimmedName, address: trimmedAddress)
                    app.showToast("Contact saved")
                    dismiss()
                }
                .padding(.bottom, 10)
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    private func labeledField(_ label: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.inter(12, .semibold))
                .foregroundStyle(Color.textSecondary)
            TextField(placeholder, text: text)
                .font(.inter(15))
                .foregroundStyle(Color.textPrimary)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(.horizontal, 12)
                .frame(height: 48)
                .background(Color.surface)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}

// MARK: - NFT detail

struct NFTDetailSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let nft: NFTItem

    private var ethPriceUSD: Double {
        app.price("ETH")
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "NFT")
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(LinearGradient(colors: nft.colors.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(height: 240)
                        Circle()
                            .fill(Color.white.opacity(0.12))
                            .frame(width: 180, height: 180)
                        Text(nft.emoji)
                            .font(.system(size: 110))
                            .shadow(color: Color.black.opacity(0.2), radius: 12, y: 6)
                    }

                    VStack(spacing: 4) {
                        Text(nft.name)
                            .font(.inter(20, .semibold))
                            .foregroundStyle(Color.textPrimary)
                            .multilineTextAlignment(.center)
                        Text(nft.collection)
                            .font(.inter(14, .medium))
                            .foregroundStyle(Color.textSecondary)
                    }

                    VStack(spacing: 0) {
                        nftRow("Collection", nft.collection)
                        Divider().opacity(0.6)
                        nftRow("Estimated value", "Ξ \(String(format: "%.2f", nft.priceETH))")
                        Divider().opacity(0.6)
                        nftRow("Value in \(app.currency.code)", app.fiat(nft.priceETH * ethPriceUSD))
                        Divider().opacity(0.6)
                        nftRow("Network", "Ethereum (mock)")
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                    .cardStyle(18)

                    VStack(spacing: 10) {
                        PrimaryButton(title: "Send NFT") {
                            app.showToast("Mock NFT transfer simulated")
                        }
                        SecondaryButton(title: "Close") {
                            dismiss()
                        }
                    }

                    Text("Sample NFT shown for the UI shell. Nothing here exists on-chain or in a real wallet.")
                        .font(.inter(11))
                        .foregroundStyle(Color.textTertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
            }
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    private func nftRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.inter(13))
                .foregroundStyle(Color.textSecondary)
            Spacer(minLength: 8)
            Text(value)
                .font(.inter(13, .semibold))
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
        }
        .padding(.vertical, 10)
    }
}
