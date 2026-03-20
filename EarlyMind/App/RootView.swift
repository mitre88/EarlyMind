// RootView.swift
// Vista raíz que decide si mostrar onboarding o contenido principal.
// iOS 26+ — SwiftUI

import SwiftUI

struct RootView: View {

    @Environment(AppState.self) private var appState

    var body: some View {
        Group {
            if !appState.hasCompletedOnboarding {
                // Primera vez: mostrar onboarding con Mochi
                OnboardingFlowView()
                    .transition(.opacity)
            } else if appState.activeChildProfile == nil && appState.childProfiles.isEmpty {
                // Sin perfiles de hijo: crear primer perfil
                CreateChildProfileView()
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.95)),
                        removal: .opacity
                    ))
            } else {
                // App principal con Tab Bar
                MainTabView()
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.98)),
                        removal: .opacity
                    ))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: appState.hasCompletedOnboarding)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: appState.activeChildProfile?.id)
    }
}
