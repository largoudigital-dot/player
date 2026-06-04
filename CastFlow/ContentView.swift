//
//  ContentView.swift
//  CastFlow
//
//  Created by Largou on 31.05.26.
//
 
import SwiftUI

struct ContentView: View {
    init() {
        // Tab Bar Appearance customization for dark mode premium look
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(white: 0.05, alpha: 1.0)
        
        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = .gray
        itemAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.gray]
        
        itemAppearance.selected.iconColor = UIColor(Theme.cyberCyan)
        itemAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Theme.cyberCyan)]
        
        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance
        
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }

    var body: some View {
        TabView {
            MainView()
                .tabItem {
                    Label("Caster", systemImage: "network")
                }
            
            IPTVMainView()
                .tabItem {
                    Label("IPTV", systemImage: "tv.circle.fill")
                }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
