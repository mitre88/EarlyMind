// MainTabView.swift
// Navegación principal con Tab Bar iOS 17+.
// iOS 26 aplica Liquid Glass automáticamente al TabView.
// Usa la API clásica .tag() para compatibilidad con iOS 17+.

import SwiftUI

struct MainTabView: View {

    @Environment(AppState.self) private var appState
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {

            // Tab 1: Home — Dashboard
            HomeView()
                .tabItem {
                    Label("Inicio", systemImage: "house.fill")
                }
                .tag(AppTab.home)

            // Tab 2: Screening — M-CHAT-R/F
            ScreeningView()
                .tabItem {
                    Label("Screening", systemImage: "checklist.checked")
                }
                .tag(AppTab.screening)

            // Tab 3: Diario — Log diario
            DiaryView()
                .tabItem {
                    Label("Diario", systemImage: "book.closed.fill")
                }
                .tag(AppTab.diary)

            // Tab 4: Desarrollo — Timeline de hitos
            DevelopmentView()
                .tabItem {
                    Label("Desarrollo", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(AppTab.development)

            // Tab 5: Claude — Monitor Dynamic Island
            ClaudeTrackerView()
                .tabItem {
                    Label("Claude", systemImage: "waveform.circle.fill")
                }
                .tag(AppTab.claude)
        }
        // iOS 26 aplica Liquid Glass automáticamente
    }
}

// MARK: - Tabs de la app

enum AppTab: Hashable {
    case home
    case screening
    case diary
    case development
    case claude
}

// MARK: - Preview

#Preview {
    MainTabView()
        .environment(AppState())
        .environment(ScreeningStore())
        .environment(ClaudeCodeMonitor())
}
