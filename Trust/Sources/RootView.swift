import SwiftUI
import UIKit

struct RootView: View {
    @EnvironmentObject var app: AppState

    init() {
        RootView.configureTabBar()
    }

    var body: some View {
        TabView(selection: $app.selectedTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(RootTab.home)
            SwapView()
                .tabItem { Label("Swap", systemImage: "arrow.left.arrow.right") }
                .tag(RootTab.swap)
            DiscoverView()
                .tabItem { Label("Discover", systemImage: "safari.fill") }
                .tag(RootTab.discover)
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(RootTab.settings)
        }
        .tint(Color.tabAccent)
        .overlay(alignment: .top) {
            ToastOverlay()
        }
    }

    static func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(hex: "#0E0E10") : UIColor.white
        }
        appearance.shadowColor = UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(hex: "#2C2C31") : UIColor(hex: "#E9E9EE")
        }
        let normalColor = UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(hex: "#8A8A96") : UIColor(hex: "#8E8E99")
        }
        let selectedColor = UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(hex: "#6C68FF") : UIColor(hex: "#0500FF")
        }
        let font = UIFont(name: "Inter-Medium", size: 10) ?? UIFont.systemFont(ofSize: 10, weight: .medium)
        let selectedFont = UIFont(name: "Inter-SemiBold", size: 10) ?? UIFont.systemFont(ofSize: 10, weight: .semibold)

        let item = appearance.stackedLayoutAppearance
        item.normal.iconColor = normalColor
        item.normal.titleTextAttributes = [.foregroundColor: normalColor, .font: font]
        item.selected.iconColor = selectedColor
        item.selected.titleTextAttributes = [.foregroundColor: selectedColor, .font: selectedFont]
        item.normal.titlePositionAdjustment = UIOffset(horizontal: 0, vertical: 0)
        item.selected.titlePositionAdjustment = UIOffset(horizontal: 0, vertical: 0)

        appearance.inlineLayoutAppearance = item
        appearance.compactInlineLayoutAppearance = item

        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
        UITabBar.appearance().unselectedItemTintColor = normalColor
    }
}
