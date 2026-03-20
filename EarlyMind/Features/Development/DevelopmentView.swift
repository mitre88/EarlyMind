// DevelopmentView.swift
// Timeline de hitos del desarrollo con señales de alerta.
// Basado en CDC "Learn the Signs. Act Early" (2022).
// Permite marcar hitos logrados y genera alertas para los retrasados.

import SwiftUI

struct DevelopmentView: View {

    @Environment(AppState.self) private var appState
    @Environment(ScreeningStore.self) private var store

    @State private var selectedAgeGroup: AgeGroup?
    @State private var selectedDomain: MilestoneDomain?
    @State private var showRedFlagsOnly = false
    @State private var appearAnimations = false

    var child: ChildProfile? { appState.activeChildProfile }

    private var filteredMilestones: [DevelopmentMilestone] {
        var milestones = DevelopmentMilestone.redFlagMilestones

        if let ageGroup = selectedAgeGroup {
            milestones = milestones.filter {
                $0.ageGroupMonths.overlaps(ageGroup.monthRange)
            }
        }
        if let domain = selectedDomain {
            milestones = milestones.filter { $0.domain == domain }
        }
        if showRedFlagsOnly {
            milestones = milestones.filter { $0.isRedFlag }
        }
        return milestones.sorted { $0.ageGroupMonths.lowerBound < $1.ageGroupMonths.lowerBound }
    }

    private var progress: Double {
        guard let child else { return 0 }
        return store.milestoneProgress(for: child)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Card de progreso
                    if let child {
                        progressCard(child: child)
                            .offset(y: appearAnimations ? 0 : -15)
                            .opacity(appearAnimations ? 1 : 0)
                    }

                    // Filtros de dominio
                    domainFilterSection
                        .offset(y: appearAnimations ? 0 : 20)
                        .opacity(appearAnimations ? 1 : 0)

                    // Timeline de hitos
                    milestonesTimeline
                        .offset(y: appearAnimations ? 0 : 30)
                        .opacity(appearAnimations ? 1 : 0)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .navigationTitle("Desarrollo")
            .navigationBarTitleDisplayMode(.large)
            .toolbarTitleMenu {
                // Filtrar por grupo de edad
                ForEach(AgeGroup.allCases, id: \.rawValue) { group in
                    Button(group.displayName, systemImage: group.icon) {
                        withAnimation {
                            selectedAgeGroup = selectedAgeGroup == group ? nil : group
                        }
                    }
                }
                Divider()
                Toggle("Solo señales de alerta", isOn: $showRedFlagsOnly.animation())
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appearAnimations = true
            }
            // Pre-filtrar por edad del niño
            if let child {
                selectedAgeGroup = child.ageGroup
            }
        }
    }

    // MARK: - Card de progreso

    private func progressCard(child: ChildProfile) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(child.name)
                        .font(.system(.headline, design: .rounded, weight: .bold))
                    Text("\(child.ageDisplayText) · \(child.ageGroup.displayName)")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                // Círculo de progreso
                ZStack {
                    Circle()
                        .stroke(Color.emPrimary.opacity(0.15), lineWidth: 5)
                        .frame(width: 55, height: 55)
                    Circle()
                        .trim(from: 0, to: CGFloat(progress))
                        .stroke(Color.emPrimary, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .frame(width: 55, height: 55)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.6, dampingFraction: 0.7), value: progress)
                    Text("\(Int(progress * 100))%")
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .contentTransition(.numericText())
                }
            }

            // Barra de hitos completados
            let relevantMilestones = DevelopmentMilestone.redFlagMilestones.filter {
                $0.ageGroupMonths.contains(child.ageInMonths)
            }
            let achieved = relevantMilestones.filter {
                store.milestoneObservation(childId: child.id, milestoneId: $0.id)?.achieved == true
            }.count

            Text("\(achieved) de \(relevantMilestones.count) hitos de su edad registrados")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)

            if relevantMilestones.isEmpty {
                Text("Sin hitos específicos para esta edad en la base de datos. Ver todos los rangos.")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.tertiary)
            }
        }
        .earlyMindCard()
    }

    // MARK: - Filtros de dominio

    private var domainFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Botón "Todos"
                DomainFilterPill(
                    text: "Todos",
                    icon: "square.grid.2x2.fill",
                    color: .emPrimary,
                    isSelected: selectedDomain == nil
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedDomain = nil
                    }
                }

                ForEach(MilestoneDomain.allCases, id: \.rawValue) { domain in
                    DomainFilterPill(
                        text: domain.rawValue.components(separatedBy: " ").first ?? domain.rawValue,
                        icon: domain.icon,
                        color: domain.color,
                        isSelected: selectedDomain == domain
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedDomain = selectedDomain == domain ? nil : domain
                        }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }

    // MARK: - Timeline de hitos

    private var milestonesTimeline: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(filteredMilestones) { milestone in
                MilestoneTimelineRow(
                    milestone: milestone,
                    observation: child.flatMap { store.milestoneObservation(childId: $0.id, milestoneId: milestone.id) },
                    onToggle: { achieved in
                        guard let child else { return }
                        let obs = MilestoneObservation(
                            childId: child.id,
                            milestoneId: milestone.id,
                            achieved: achieved
                        )
                        store.recordMilestone(obs)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        if achieved {
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                        }
                    }
                )
            }

            if filteredMilestones.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass.circle")
                        .font(.largeTitle)
                        .foregroundStyle(.tertiary)
                    Text("Sin hitos para estos filtros")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            }
        }
    }
}

// MARK: - Fila de hito en la timeline

struct MilestoneTimelineRow: View {

    let milestone: DevelopmentMilestone
    let observation: MilestoneObservation?
    let onToggle: (Bool) -> Void

    @State private var isExpanded = false

    private var isAchieved: Bool { observation?.achieved == true }
    private var hasObservation: Bool { observation != nil }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {

                // Línea de timeline + icono
                VStack(spacing: 0) {
                    // Línea superior
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 2)
                        .frame(height: 20)

                    // Icono de estado
                    ZStack {
                        Circle()
                            .fill(isAchieved ? milestone.domain.color : (hasObservation ? Color.emWarning.opacity(0.15) : Color.gray.opacity(0.1)))
                            .frame(width: 34, height: 34)
                        Image(systemName: isAchieved ? "checkmark" : (milestone.isRedFlag ? "exclamationmark" : "minus"))
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(isAchieved ? .white : (milestone.isRedFlag && !isAchieved && hasObservation ? Color.emWarning : Color.gray))
                    }
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isAchieved)

                    // Línea inferior
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
                .frame(width: 34)

                // Contenido del hito
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        // Rango de edad
                        Text("\(milestone.ageGroupMonths.lowerBound)-\(milestone.ageGroupMonths.upperBound)m")
                            .font(.system(.caption2, design: .rounded, weight: .bold))
                            .foregroundStyle(milestone.domain.color)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(milestone.domain.color.opacity(0.12), in: Capsule())

                        // Etiqueta de señal de alerta
                        if milestone.isRedFlag {
                            Label("Señal clave", systemImage: "exclamationmark.triangle.fill")
                                .font(.system(.caption2, design: .rounded, weight: .medium))
                                .foregroundStyle(Color.emWarning)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.emWarning.opacity(0.1), in: Capsule())
                        }

                        Spacer()

                        // Toggle de logrado
                        Button {
                            onToggle(!isAchieved)
                        } label: {
                            Image(systemName: isAchieved ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(isAchieved ? milestone.domain.color : Color.gray.opacity(0.4))
                                .symbolEffect(.bounce, value: isAchieved)
                        }
                        .buttonStyle(.plain)
                    }

                    // Descripción
                    Text(milestone.description)
                        .font(.system(.subheadline, design: .rounded))
                        .fixedSize(horizontal: false, vertical: true)

                    // Descripción de señal de alerta (expandible)
                    if let redFlagDesc = milestone.redFlagDescription, !isAchieved {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                isExpanded.toggle()
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                    .font(.caption2)
                                Text("¿Qué observar si no lo logra?")
                                    .font(.system(.caption, design: .rounded, weight: .medium))
                            }
                            .foregroundStyle(Color.emWarning)
                        }
                        .buttonStyle(.plain)

                        if isExpanded {
                            Text(redFlagDesc)
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)
                                .background(Color.emWarning.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .transition(.opacity.combined(with: .scale(scale: 0.97)))
                        }
                    }

                    // Fuente científica
                    Text(milestone.sourceReference)
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(.tertiary)

                    Spacer()
                        .frame(height: 16)
                }
                .padding(.top, 4)
            }
        }
    }
}

// MARK: - Pill de filtro de dominio

struct DomainFilterPill: View {
    let text: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption)
                Text(text)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
            }
            .foregroundStyle(isSelected ? .white : color)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(isSelected ? color : color.opacity(0.1))
                    .shadow(color: isSelected ? color.opacity(0.3) : .clear, radius: 4, y: 2)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Preview

#Preview {
    let appState = AppState()
    appState.childProfiles = [
        ChildProfile(name: "Lucas", birthDate: Calendar.current.date(byAdding: .month, value: -18, to: Date())!)
    ]
    appState.activeChildProfile = appState.childProfiles.first

    return DevelopmentView()
        .environment(appState)
        .environment(ScreeningStore())
}
