// HomeView.swift
// Dashboard principal con Mochi, resumen del niño y accesos rápidos.
// Muestra el estado actual de riesgo, último screening y próximos pasos.

import SwiftUI

struct HomeView: View {

    @Environment(AppState.self) private var appState
    @Environment(ScreeningStore.self) private var store
    @Environment(ClaudeCodeMonitor.self) private var claudeMonitor

    @State private var mochiMood: MochiMood = .idle
    @State private var showChildPicker = false
    @State private var showAgeBasedScreening = false
    @State private var appearAnimations = false

    var child: ChildProfile? { appState.activeChildProfile }
    var latestResult: MCHATResult? {
        guard let child else { return nil }
        return store.latestScreening(for: child.id)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Header con Mochi y perfil del niño
                    headerSection
                        .offset(y: appearAnimations ? 0 : -20)
                        .opacity(appearAnimations ? 1 : 0)

                    // Resultado del último screening (si existe)
                    if let result = latestResult {
                        lastScreeningCard(result: result)
                            .offset(y: appearAnimations ? 0 : 20)
                            .opacity(appearAnimations ? 1 : 0)
                    } else {
                        noScreeningCard
                            .offset(y: appearAnimations ? 0 : 20)
                            .opacity(appearAnimations ? 1 : 0)
                    }

                    // Resumen de señales de alerta recientes
                    recentBehaviorSection
                        .offset(y: appearAnimations ? 0 : 25)
                        .opacity(appearAnimations ? 1 : 0)

                    // Quick actions
                    quickActionsSection
                        .offset(y: appearAnimations ? 0 : 30)
                        .opacity(appearAnimations ? 1 : 0)

                    // Estado de Claude Code (mini)
                    claudeStatusMini
                        .offset(y: appearAnimations ? 0 : 35)
                        .opacity(appearAnimations ? 1 : 0)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .navigationTitle("EarlyMind")
            .navigationBarTitleDisplayMode(.large)
            .toolbarTitleMenu {
                // Cambiar perfil de hijo activo
                ForEach(appState.childProfiles) { profile in
                    Button(profile.name, systemImage: "person.circle") {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            appState.activeChildProfile = profile
                        }
                    }
                }
                Divider()
                Button("Agregar hijo/a", systemImage: "plus.circle") {
                    showChildPicker = true
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appearAnimations = true
            }
            updateMochiMood()
        }
        .onChange(of: latestResult?.riskLevel) { _, _ in
            updateMochiMood()
        }
        .sheet(isPresented: $showChildPicker) {
            CreateChildProfileView()
        }
        .sheet(isPresented: $showAgeBasedScreening) {
            AgeBasedScreeningView()
        }
    }

    // MARK: - Header con Mochi

    private var headerSection: some View {
        HStack(alignment: .top, spacing: 16) {
            // Mochi mascota
            VStack {
                MochiMascot(mood: mochiMood, size: 90)
            }

            // Info del niño
            VStack(alignment: .leading, spacing: 6) {
                if let child {
                    Text("Hola,")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)

                    Text(child.name)
                        .font(.system(.title2, design: .rounded, weight: .bold))

                    HStack(spacing: 6) {
                        Image(systemName: "figure.child")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(child.ageDisplayText)
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.secondary)
                    }

                    if child.isEligibleForMCHAT {
                        Label("Edad para M-CHAT-R/F", systemImage: "checkmark.seal.fill")
                            .font(.system(.caption, design: .rounded, weight: .medium))
                            .foregroundStyle(Color.emSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.emSecondary.opacity(0.12))
                            )
                    }
                } else {
                    Text("Sin perfil activo")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .earlyMindCard()
    }

    // MARK: - Card del último screening

    private func lastScreeningCard(result: MCHATResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Último Screening M-CHAT-R/F", systemImage: "checklist.checked")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                Spacer()
                Text(result.completedAt, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Nivel de riesgo con color
            HStack(spacing: 10) {
                Image(systemName: result.riskLevel.icon)
                    .font(.title2)
                    .foregroundStyle(result.riskLevel.color)
                    .symbolEffect(.pulse, value: result.riskLevel == .high)

                VStack(alignment: .leading, spacing: 2) {
                    Text(result.riskLevel.rawValue)
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .foregroundStyle(result.riskLevel.color)
                    Text("Score: \(result.riskScore)/20")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Barra de progreso de riesgo
                RiskProgressBar(score: result.riskScore, maxScore: 20)
                    .frame(width: 80, height: 8)
            }

            Text(result.riskLevel.actionTitle)
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)
                .padding(.top, 2)
        }
        .earlyMindCard()
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(result.riskLevel.color.opacity(0.3), lineWidth: 1.5)
        )
    }

    // MARK: - Sin screening aún

    private var noScreeningCard: some View {
        VStack(spacing: 14) {
            Image(systemName: "checklist")
                .font(.largeTitle)
                .foregroundStyle(Color.emPrimary.opacity(0.7))

            Text("Aún no hay evaluaciones")
                .font(.system(.headline, design: .rounded, weight: .semibold))

            if let child {
                if child.isEligibleForMCHAT {
                    Text("\(child.name) tiene \(child.ageInMonths) meses — edad ideal para el M-CHAT-R/F y la evaluacion por edad")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 12) {
                        NavigationLink(destination: ScreeningView()) {
                            Text("M-CHAT-R/F")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                                .foregroundStyle(Color.emPrimary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().strokeBorder(Color.emPrimary, lineWidth: 1.5))
                        }

                        Button {
                            showAgeBasedScreening = true
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        } label: {
                            Text("Por edad")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(Color.emSecondary))
                        }
                    }
                } else if child.isEligibleForAgeScreening {
                    Text("\(child.name) tiene \(child.ageDisplayText) — disponible la evaluacion por edad (CDC + CARS-2)")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    Button {
                        showAgeBasedScreening = true
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    } label: {
                        Text("Iniciar evaluacion por edad")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color.emSecondary))
                    }
                } else {
                    Text("Las evaluaciones estan disponibles a partir de los 12 meses")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .padding(.vertical, 8)
        .earlyMindCard()
    }

    // MARK: - Comportamientos recientes

    private var recentBehaviorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Diario Reciente")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                NavigationLink("Ver todo", destination: DiaryView())
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundStyle(Color.emPrimary)
            }

            if let child {
                let recentLogs = store.behaviorLogs(for: child.id, limit: 3)
                if recentLogs.isEmpty {
                    Text("No hay entradas en el diario todavía")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.tertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 8)
                } else {
                    ForEach(recentLogs.prefix(3)) { entry in
                        BehaviorLogRowMini(entry: entry)
                    }
                }
            }
        }
        .earlyMindCard()
    }

    // MARK: - Quick actions

    private var quickActionsSection: some View {
        VStack(spacing: 12) {
            // Acción primaria: evaluacion por edad (siempre visible)
            if let child, child.isEligibleForAgeScreening {
                Button {
                    showAgeBasedScreening = true
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "chart.bar.doc.horizontal.fill")
                            .font(.title2)
                            .foregroundStyle(.white)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Iniciar evaluacion por edad")
                                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                                .foregroundStyle(.white)
                            Text("Señales de alerta para \(child.ageDisplayText) — basado en CDC + CARS-2")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(.white.opacity(0.85))
                        }

                        Spacer()

                        Image(systemName: "arrow.right")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.emSecondary, Color.emPrimary],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: Color.emSecondary.opacity(0.35), radius: 8, y: 3)
                    )
                }
                .buttonStyle(.plain)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                QuickActionCard(
                    title: "Agregar al diario",
                    icon: "plus.circle.fill",
                    color: .emSecondary,
                    destination: AnyView(DiaryView())
                )
                QuickActionCard(
                    title: "Ver hitos",
                    icon: "chart.line.uptrend.xyaxis",
                    color: .emPrimary,
                    destination: AnyView(DevelopmentView())
                )
                QuickActionCard(
                    title: "M-CHAT-R/F",
                    icon: "checklist.checked",
                    color: .emLavender,
                    destination: AnyView(ScreeningView())
                )
                QuickActionCard(
                    title: "Exportar PDF",
                    icon: "doc.fill",
                    color: .emAccent,
                    destination: AnyView(ExportView())
                )
            }
        }
    }

    // MARK: - Estado Claude mini

    private var claudeStatusMini: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(claudeMonitor.isClaudeActive ? Color.emPrimary.opacity(0.15) : Color.gray.opacity(0.1))
                    .frame(width: 36, height: 36)

                Image(systemName: claudeMonitor.isClaudeActive ? "waveform.circle.fill" : "waveform.circle")
                    .font(.title3)
                    .foregroundStyle(claudeMonitor.isClaudeActive ? Color.emPrimary : Color.gray)
                    .symbolEffect(
                        .variableColor.iterative,
                        isActive: claudeMonitor.isClaudeActive
                    )
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Claude Code")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                Text(claudeMonitor.isClaudeActive ? "Activo — Dynamic Island visible" : "En reposo")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            NavigationLink(destination: ClaudeTrackerView()) {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .earlyMindCard(padding: 12)
    }

    // MARK: - Lógica de Mochi según estado

    private func updateMochiMood() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            switch latestResult?.riskLevel {
            case .low:    mochiMood = .happy
            case .medium: mochiMood = .worried
            case .high:   mochiMood = .worried
            case nil:     mochiMood = .encouraging
            }
        }
    }
}

// MARK: - Componentes auxiliares

struct RiskProgressBar: View {
    let score: Int
    let maxScore: Int

    private var progress: Double {
        Double(score) / Double(maxScore)
    }

    private var color: Color {
        if progress < 0.15 { return .emSuccess }
        if progress < 0.4  { return .emWarning }
        return .emError
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.gray.opacity(0.15))
                Capsule()
                    .fill(color)
                    .frame(width: geo.size.width * progress)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: progress)
            }
        }
    }
}

struct BehaviorLogRowMini: View {
    let entry: BehaviorLogEntry

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: entry.category.icon)
                .font(.subheadline)
                .foregroundStyle(entry.severity.color)
                .frame(width: 28, height: 28)
                .background(
                    Circle()
                        .fill(entry.severity.color.opacity(0.12))
                )

            VStack(alignment: .leading, spacing: 1) {
                Text(entry.category.rawValue)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                Text(entry.observation)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Text(entry.date, style: .relative)
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 3)
    }
}

struct QuickActionCard: View {
    let title: String
    let icon: String
    let color: Color
    let destination: AnyView

    @State private var isPressed = false

    var body: some View {
        NavigationLink(destination: destination) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)

                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .earlyMindCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    let appState = AppState()
    appState.childProfiles = [
        ChildProfile(name: "Sofía", birthDate: Calendar.current.date(byAdding: .month, value: -20, to: Date())!)
    ]
    appState.activeChildProfile = appState.childProfiles.first

    return HomeView()
        .environment(appState)
        .environment(ScreeningStore())
        .environment(ClaudeCodeMonitor())
}
