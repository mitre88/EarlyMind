// MainTabView.swift
// Navegación principal con Tab Bar iOS 26 (Liquid Glass automático).
// 5 tabs: Home, Screening, Diario, Desarrollo, Claude.

import SwiftUI

struct MainTabView: View {

    @Environment(AppState.self) private var appState
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {

            // Tab 1: Home — Dashboard
            Tab("Inicio", systemImage: "house.fill", value: AppTab.home) {
                HomeView()
            }

            // Tab 2: Screening — M-CHAT-R/F
            Tab("Screening", systemImage: "checklist.checked", value: AppTab.screening) {
                ScreeningView()
            }

            // Tab 3: Diario — Log diario
            Tab("Diario", systemImage: "book.closed.fill", value: AppTab.diary) {
                DiaryView()
            }

            // Tab 4: Desarrollo — Timeline de hitos
            Tab("Desarrollo", systemImage: "chart.line.uptrend.xyaxis", value: AppTab.development) {
                DevelopmentView()
            }

            // Tab 5: Claude — Monitor Dynamic Island
            Tab("Claude", systemImage: "waveform.circle.fill", value: AppTab.claude) {
                ClaudeTrackerView()
            }
        }
        .tabViewStyle(.automatic)
        // iOS 26 aplica Liquid Glass automáticamente al TabView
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
