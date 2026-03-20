// OnboardingFlowView.swift
// Pantalla de bienvenida con Mochi — 3 slides de beneficios clave.
// Presenta el valor de EarlyMind de forma cálida y accesible.

import SwiftUI

struct OnboardingFlowView: View {

    @Environment(AppState.self) private var appState

    @State private var currentPage = 0
    @State private var isAnimatingIn = false

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Conoce a Mochi",
            description: "Tu compañero/a de crianza. Mochi te acompaña en el seguimiento del desarrollo de tu hijo/a con amor y ciencia.",
            systemImage: "brain.head.profile",
            accentColor: .emMochi,
            isMochiPage: true
        ),
        OnboardingPage(
            title: "Screening M-CHAT-R/F",
            description: "El cuestionario científico validado más usado en el mundo para detectar señales tempranas de autismo en niños de 16 a 30 meses.",
            systemImage: "checklist.checked",
            accentColor: .emPrimary,
            isMochiPage: false
        ),
        OnboardingPage(
            title: "Actúa Temprano. Marca la Diferencia.",
            description: "La detección temprana y la intervención oportuna son los factores más importantes para el desarrollo de tu hijo/a. Cada día cuenta.",
            systemImage: "heart.text.square.fill",
            accentColor: .emSecondary,
            isMochiPage: false
        )
    ]

    var body: some View {
        ZStack {
            // Fondo gradiente cálido
            LinearGradient(
                colors: [
                    Color(red: 0.96, green: 0.90, blue: 0.97),
                    Color(red: 0.88, green: 0.93, blue: 0.99)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Slides con TabView (paginado)
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        OnboardingPageView(page: page, isVisible: currentPage == index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(maxHeight: .infinity)

                // Indicadores de página
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(currentPage == index ? Color.emPrimary : Color.emPrimary.opacity(0.25))
                            .frame(width: currentPage == index ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
                    }
                }
                .padding(.bottom, 20)

                // Botones de navegación
                VStack(spacing: 12) {
                    if currentPage < pages.count - 1 {
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                currentPage += 1
                            }
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            Text("Siguiente")
                                .font(.system(.body, design: .rounded, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    Capsule()
                                        .fill(Color.emPrimary)
                                        .shadow(color: Color.emPrimary.opacity(0.4), radius: 8, y: 4)
                                )
                        }
                        .padding(.horizontal, 32)

                        Button("Omitir") {
                            completeOnboarding()
                        }
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                    } else {
                        Button {
                            completeOnboarding()
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        } label: {
                            Text("Comenzar")
                                .font(.system(.body, design: .rounded, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.emPrimary, Color.emSecondary],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .shadow(color: Color.emPrimary.opacity(0.4), radius: 12, y: 5)
                                )
                        }
                        .padding(.horizontal, 32)
                        .scaleEffect(isAnimatingIn ? 1.0 : 0.9)
                        .opacity(isAnimatingIn ? 1.0 : 0.0)
                        .onAppear {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.3)) {
                                isAnimatingIn = true
                            }
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
    }

    private func completeOnboarding() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            appState.hasCompletedOnboarding = true
        }
    }
}

// MARK: - Página individual del onboarding

struct OnboardingPage {
    let title: String
    let description: String
    let systemImage: String
    let accentColor: Color
    var isMochiPage: Bool = false
}

struct OnboardingPageView: View {

    let page: OnboardingPage
    let isVisible: Bool

    @State private var titleVisible = false
    @State private var descVisible = false
    @State private var iconVisible = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Icono / Mochi
            Group {
                if page.isMochiPage {
                    MochiWithPhrase(mood: .encouraging, size: 140)
                } else {
                    ZStack {
                        Circle()
                            .fill(page.accentColor.opacity(0.15))
                            .frame(width: 130, height: 130)

                        Image(systemName: page.systemImage)
                            .font(.system(size: 55))
                            .foregroundStyle(page.accentColor)
                            .symbolEffect(.bounce, value: isVisible)
                    }
                }
            }
            .scaleEffect(iconVisible ? 1.0 : 0.5)
            .opacity(iconVisible ? 1.0 : 0.0)

            // Texto
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.primary)
                    .opacity(titleVisible ? 1.0 : 0.0)
                    .offset(y: titleVisible ? 0 : 20)

                Text(page.description)
                    .font(.system(.body, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .opacity(descVisible ? 1.0 : 0.0)
                    .offset(y: descVisible ? 0 : 15)
            }

            Spacer()
            Spacer()
        }
        .onChange(of: isVisible) { _, visible in
            if visible {
                animateIn()
            } else {
                resetAnimations()
            }
        }
        .onAppear {
            if isVisible { animateIn() }
        }
    }

    private func animateIn() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            iconVisible = true
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.15)) {
            titleVisible = true
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.25)) {
            descVisible = true
        }
    }

    private func resetAnimations() {
        titleVisible = false
        descVisible = false
        iconVisible = false
    }
}

// MARK: - Preview

#Preview {
    OnboardingFlowView()
        .environment(AppState())
}
