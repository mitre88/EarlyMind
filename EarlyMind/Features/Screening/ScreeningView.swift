// ScreeningView.swift
// Vista de la lista de screenings disponibles.
// Muestra el M-CHAT-R/F y los cuestionarios por edad.

import SwiftUI

struct ScreeningView: View {

    @Environment(AppState.self) private var appState
    @Environment(ScreeningStore.self) private var store

    @State private var showMCHATFlow = false
    @State private var showAgeBasedFlow = false
    @State private var showDisclaimer = false
    @State private var selectedResult: MCHATResult?
    @State private var appearAnimations = false

    var child: ChildProfile? { appState.activeChildProfile }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Aviso médico compacto
                    medicalAlertBanner
                        .offset(y: appearAnimations ? 0 : 15)
                        .opacity(appearAnimations ? 1 : 0)

                    // Banner M-CHAT-R/F
                    mchatBanner
                        .offset(y: appearAnimations ? 0 : 20)
                        .opacity(appearAnimations ? 1 : 0)

                    // Banner evaluacion por edad
                    ageBasedBanner
                        .offset(y: appearAnimations ? 0 : 25)
                        .opacity(appearAnimations ? 1 : 0)

                    // Historial de screenings
                    screeningHistory
                        .offset(y: appearAnimations ? 0 : 30)
                        .opacity(appearAnimations ? 1 : 0)

                    // Info científica
                    scienceInfoSection
                        .offset(y: appearAnimations ? 0 : 40)
                        .opacity(appearAnimations ? 1 : 0)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .navigationTitle("Evaluaciones")
            .navigationBarTitleDisplayMode(.large)
            .toolbarTitleMenu {
                Button("M-CHAT-R/F (16-30 meses)", systemImage: "checklist.checked") {
                    showMCHATFlow = true
                }
                Button("Evaluación por edad (1-6 años)", systemImage: "chart.bar.doc.horizontal") {
                    showAgeBasedFlow = true
                }
                Button("Aviso médico", systemImage: "heart.text.square") {
                    showDisclaimer = true
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appearAnimations = true
            }
        }
        .sheet(isPresented: $showMCHATFlow) {
            MCHATFlowView()
        }
        .sheet(isPresented: $showAgeBasedFlow) {
            AgeBasedScreeningView()
        }
        .sheet(isPresented: $showDisclaimer) {
            MedicalDisclaimerView(isFromSettings: true)
        }
        .sheet(item: $selectedResult) { result in
            MCHATResultView(result: result)
        }
    }

    // MARK: - Banner de aviso médico compacto

    private var medicalAlertBanner: some View {
        Button {
            showDisclaimer = true
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "heart.text.square.fill")
                    .font(.title3)
                    .foregroundStyle(Color.emPrimary)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Herramienta de orientación")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(.primary)
                    Text("No reemplaza el diagnóstico profesional. Toca para leer el aviso médico completo.")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.emPrimary.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.emPrimary.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Banner M-CHAT-R/F

    private var mchatBanner: some View {
        Button {
            if let child, child.isEligibleForMCHAT {
                showMCHATFlow = true
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("M-CHAT-R/F")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)
                        Text("Modified Checklist for Autism in Toddlers")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer()
                    Image(systemName: "checklist.checked")
                        .font(.largeTitle)
                        .foregroundStyle(.white.opacity(0.9))
                        .symbolEffect(.bounce.up, value: showMCHATFlow)
                }

                Divider()
                    .background(.white.opacity(0.3))

                HStack(spacing: 16) {
                    InfoPill(text: "20 preguntas", icon: "list.number")
                    InfoPill(text: "16-30 meses", icon: "calendar")
                    InfoPill(text: "~5 min", icon: "clock")
                }

                if let child {
                    if child.isEligibleForMCHAT {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.white)
                            Text("\(child.name) es elegible (\(child.ageInMonths) meses)")
                                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                                .foregroundStyle(.white)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 14)
                        .background(.white.opacity(0.2), in: Capsule())
                    } else {
                        Text("Este screening es para niños de 16-30 meses. \(child.name) tiene \(child.ageInMonths) meses.")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.emPrimary, Color.emLavender],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.emPrimary.opacity(0.35), radius: 12, y: 5)
            )
        }
        .buttonStyle(.plain)
        .disabled(!(child?.isEligibleForMCHAT ?? false))
    }

    // MARK: - Banner evaluacion por edad

    private var ageBasedBanner: some View {
        Button {
            if let child, child.ageInMonths >= 12 && child.ageInMonths <= 72 {
                showAgeBasedFlow = true
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Evaluacion por Edad")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)
                        Text("Señales de alerta CDC + CARS-2 adaptado")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer()
                    Image(systemName: "chart.bar.doc.horizontal.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.white.opacity(0.9))
                        .symbolEffect(.bounce.up, value: showAgeBasedFlow)
                }

                Divider()
                    .background(.white.opacity(0.3))

                HStack(spacing: 16) {
                    InfoPill(text: "8-12 preguntas", icon: "list.number")
                    InfoPill(text: "1 a 6 años", icon: "calendar")
                    InfoPill(text: "~4 min", icon: "clock")
                }

                if let child {
                    let eligible = child.ageInMonths >= 12 && child.ageInMonths <= 72
                    if eligible {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.white)
                            Text("\(child.name) (\(child.ageDisplayText)) — evaluacion disponible")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                                .foregroundStyle(.white)
                        }
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(.white.opacity(0.2), in: Capsule())
                    } else {
                        Text("Disponible para niños de 12 meses a 6 años.")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.emSecondary, Color(red: 0.22, green: 0.55, blue: 0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.emSecondary.opacity(0.35), radius: 12, y: 5)
            )
        }
        .buttonStyle(.plain)
        .disabled(!(child.map { $0.ageInMonths >= 12 && $0.ageInMonths <= 72 } ?? false))
    }

    // MARK: - Historial de screenings

    private var screeningHistory: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Historial")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            if let child {
                let results = store.screenings(for: child.id)
                if results.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.largeTitle)
                            .foregroundStyle(.tertiary)
                        Text("Sin screenings realizados")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .earlyMindCard()
                } else {
                    ForEach(results) { result in
                        ScreeningHistoryRow(result: result)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedResult = result
                                }
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            }
                    }
                }
            }
        }
    }

    // MARK: - Sección de información científica

    private var scienceInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Base Científica")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            VStack(alignment: .leading, spacing: 10) {
                ScienceInfoRow(
                    title: "M-CHAT-R/F Validado",
                    description: "Robins et al. (2014). JAMA Pediatrics. Sensibilidad 87.8%, especificidad 98.9%",
                    icon: "doc.badge.checkmark",
                    color: .emPrimary
                )
                ScienceInfoRow(
                    title: "Joint Attention",
                    description: "Mundy (2016). La atención conjunta es el predictor más temprano y confiable de ASD.",
                    icon: "eyes.inverse",
                    color: .emSecondary
                )
                ScienceInfoRow(
                    title: "Intervención Temprana",
                    description: "Cada mes de intervención antes de los 3 años mejora significativamente el pronóstico.",
                    icon: "clock.badge.checkmark",
                    color: .emAccent
                )
            }
            .earlyMindCard()

            Text("⚠️ Este screening NO reemplaza un diagnóstico profesional. Consulta siempre con un pediatra o especialista.")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.emWarning.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(Color.emWarning.opacity(0.3), lineWidth: 1)
                        )
                )
        }
    }
}

// MARK: - Componentes auxiliares

struct InfoPill: View {
    let text: String
    let icon: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.system(.caption, design: .rounded, weight: .medium))
        }
        .foregroundStyle(.white.opacity(0.9))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.white.opacity(0.2), in: Capsule())
    }
}

struct ScreeningHistoryRow: View {
    let result: MCHATResult

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(result.riskLevel.color.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: result.riskLevel.icon)
                    .font(.title3)
                    .foregroundStyle(result.riskLevel.color)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(result.riskLevel.rawValue)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(result.riskLevel.color)
                Text("Score: \(result.riskScore)/20 · \(result.failedQuestions.count) respuestas de riesgo")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(result.completedAt, style: .date)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.tertiary)
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .earlyMindCard(padding: 14)
    }
}

struct ScienceInfoRow: View {
    let title: String
    let description: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(color)
                .frame(width: 22)
                .padding(.top, 1)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                Text(description)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ScreeningView()
        .environment(AppState())
        .environment(ScreeningStore())
}
