// RootView.swift
// Vista raíz que decide si mostrar onboarding, disclaimer médico o contenido principal.
// Flujo: Onboarding → Disclaimer médico → Crear perfil → App principal
// iOS 26+ — SwiftUI

import SwiftUI

struct RootView: View {

    @Environment(AppState.self) private var appState

    @State private var disclaimerAccepted: Bool = UserDefaults.standard.bool(forKey: "em_hasAcceptedDisclaimer")

    var body: some View {
        ZStack {
            if !appState.hasCompletedOnboarding {
                // Primera vez: mostrar onboarding con Mochi
                OnboardingFlowView()
                    .transition(.opacity)
            } else if !disclaimerAccepted {
                // Segunda pantalla: aviso médico obligatorio (Guideline 5.1.3 App Store)
                MedicalDisclaimerView(onAccept: {
                    UserDefaults.standard.set(true, forKey: "em_hasAcceptedDisclaimer")
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        disclaimerAccepted = true
                    }
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                })
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .bottom)),
                    removal: .opacity
                ))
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
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: disclaimerAccepted)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: appState.activeChildProfile?.id)
    }
}
