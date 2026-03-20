// ClaudeTrackerView.swift
// Vista del monitor de procesos Claude Code con control del Dynamic Island.
// Muestra estado activo/inactivo, inicia/detiene la Live Activity.

import SwiftUI
import ActivityKit

struct ClaudeTrackerView: View {

    @Environment(AppState.self) private var appState
    @Environment(ClaudeCodeMonitor.self) private var monitor

    @State private var isLiveActivityRunning = false
    @State private var mochiMood: MochiMood = .idle
    @State private var pulseScale: CGFloat = 1.0
    @State private var showInstructions = false
    @State private var appearAnimations = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Header principal con Mochi y estado
                    statusHeader
                        .offset(y: appearAnimations ? 0 : -20)
                        .opacity(appearAnimations ? 1 : 0)

                    // Card de control Live Activity
                    liveActivityCard
                        .offset(y: appearAnimations ? 0 : 20)
                        .opacity(appearAnimations ? 1 : 0)

                    // Estadísticas de conexión
                    connectionStatsCard
                        .offset(y: appearAnimations ? 0 : 30)
                        .opacity(appearAnimations ? 1 : 0)

                    // Instrucciones de configuración
                    setupInstructionsCard
                        .offset(y: appearAnimations ? 0 : 40)
                        .opacity(appearAnimations ? 1 : 0)

                    // Información del Dynamic Island
                    dynamicIslandInfoCard
                        .offset(y: appearAnimations ? 0 : 50)
                        .opacity(appearAnimations ? 1 : 0)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .navigationTitle("Claude Code")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showInstructions.toggle()
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Image(systemName: "questionmark.circle")
                            .foregroundStyle(Color.emPrimary)
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appearAnimations = true
            }
            monitor.startMonitoring()
            updateMochi()
        }
        .onChange(of: monitor.isClaudeActive) { _, active in
            updateMochi()
            if active {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    pulseScale = 1.15
                }
            } else {
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    pulseScale = 1.03
                }
            }
        }
        .sheet(isPresented: $showInstructions) {
            ClaudeHelperInstructionsView()
        }
    }

    // MARK: - Header de estado

    private var statusHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                // Pulso de fondo cuando está activo
                if monitor.isClaudeActive {
                    Circle()
                        .fill(Color.emPrimary.opacity(0.12))
                        .frame(width: 130, height: 130)
                        .scaleEffect(pulseScale)
                        .animation(
                            .easeInOut(duration: 0.8).repeatForever(autoreverses: true),
                            value: pulseScale
                        )
                }

                MochiMascot(mood: mochiMood, size: 95)
            }

            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(monitor.isClaudeActive ? Color.emSecondary : Color.gray.opacity(0.4))
                        .frame(width: 10, height: 10)
                        .shadow(color: monitor.isClaudeActive ? Color.emSecondary.opacity(0.6) : .clear, radius: 4)
                        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: monitor.isClaudeActive), value: monitor.isClaudeActive)

                    Text(monitor.isClaudeActive ? "Claude Code Activo" : "Claude Code en Reposo")
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .contentTransition(.opacity)
                        .animation(.spring(response: 0.3), value: monitor.isClaudeActive)
                }

                if let lastCheck = monitor.lastCheckDate {
                    Text("Última verificación: \(lastCheck, style: .relative)")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .earlyMindCard()
    }

    // MARK: - Control de Live Activity

    private var liveActivityCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Dynamic Island", systemImage: "iphone.gen3.radiowaves.left.and.right")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))

            Text("Muestra el estado de Claude Code en el Dynamic Island (o notificación en dispositivos sin él).")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                // Botón iniciar/detener Live Activity
                Button {
                    Task {
                        if isLiveActivityRunning {
                            await ClaudeTrackerLiveActivity.shared.end()
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                isLiveActivityRunning = false
                            }
                        } else {
                            await ClaudeTrackerLiveActivity.shared.start()
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                isLiveActivityRunning = true
                            }
                        }
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }
                } label: {
                    Label(
                        isLiveActivityRunning ? "Detener" : "Iniciar Live Activity",
                        systemImage: isLiveActivityRunning ? "stop.circle.fill" : "play.circle.fill"
                    )
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(isLiveActivityRunning ? Color.emError : Color.emPrimary)
                            .shadow(
                                color: (isLiveActivityRunning ? Color.emError : Color.emPrimary).opacity(0.35),
                                radius: 6, y: 3
                            )
                    )
                }

                // Indicador de disponibilidad
                if ActivityAuthorizationInfo().areActivitiesEnabled {
                    Label("Disponible", systemImage: "checkmark.circle.fill")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(Color.emSecondary)
                } else {
                    Label("Activa en ajustes", systemImage: "exclamationmark.circle.fill")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(Color.emWarning)
                }
            }

            // Estado visual del Dynamic Island
            DynamicIslandPreview(isActive: monitor.isClaudeActive)
        }
        .earlyMindCard()
    }

    // MARK: - Estadísticas de conexión

    private var connectionStatsCard: some View {
        HStack(spacing: 0) {
            StatItem(
                value: monitor.isMonitoring ? "ON" : "OFF",
                label: "Monitor",
                icon: "antenna.radiowaves.left.and.right",
                color: monitor.isMonitoring ? .emSecondary : .gray
            )

            Divider().frame(height: 40)

            StatItem(
                value: "7891",
                label: "Puerto local",
                icon: "network",
                color: .emPrimary
            )

            Divider().frame(height: 40)

            StatItem(
                value: "5s",
                label: "Intervalo",
                icon: "clock.arrow.circlepath",
                color: .emLavender
            )
        }
        .earlyMindCard(padding: 12)
    }

    // MARK: - Instrucciones de configuración

    private var setupInstructionsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Configuración rápida", systemImage: "terminal.fill")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))

            Text("Copia y ejecuta este script en tu Mac para que EarlyMind detecte Claude Code automáticamente:")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)

            // Script de terminal
            VStack(alignment: .leading, spacing: 4) {
                Text(helperScript)
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(Color(red: 0.3, green: 0.8, blue: 0.4))
                    .padding(10)
            }
            .background(Color(red: 0.08, green: 0.08, blue: 0.12))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            Button {
                UIPasteboard.general.string = helperScript
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } label: {
                Label("Copiar script", systemImage: "doc.on.doc.fill")
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundStyle(Color.emPrimary)
            }
        }
        .earlyMindCard()
    }

    // MARK: - Info del Dynamic Island

    private var dynamicIslandInfoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Cómo funciona", systemImage: "info.circle.fill")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Color.emPrimary)

            VStack(alignment: .leading, spacing: 8) {
                InfoRow(icon: "waveform.circle.fill", text: "Cuando Claude Code está activo, el Dynamic Island pulsa con una animación más intensa", color: .emPrimary)
                InfoRow(icon: "moon.circle.fill", text: "En reposo, el icono respira suavemente en el Dynamic Island", color: .emLavender)
                InfoRow(icon: "iphone.gen3", text: "En iPhones sin Dynamic Island, aparece como una notificación en la pantalla de bloqueo", color: .emSecondary)
                InfoRow(icon: "network", text: "La detección usa un servidor HTTP local en el puerto 7891. No requiere internet.", color: .emAccent)
            }
        }
        .earlyMindCard()
    }

    // MARK: - Helpers

    private func updateMochi() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            mochiMood = monitor.isClaudeActive ? .excited : .idle
        }
    }

    private var helperScript: String {
        """
        #!/bin/bash
        while true; do
          pids=$(pgrep -f "claude" 2>/dev/null)
          if [ -n "$pids" ]; then
            curl -s -X POST http://localhost:7891/active 2>/dev/null
          else
            curl -s -X POST http://localhost:7891/idle 2>/dev/null
          fi
          sleep 5
        done
        """
    }
}

// MARK: - Preview del Dynamic Island

struct DynamicIslandPreview: View {
    let isActive: Bool

    @State private var breathScale: CGFloat = 1.0

    var body: some View {
        HStack {
            Spacer()
            ZStack {
                // Fondo del Dynamic Island
                Capsule()
                    .fill(Color.black)
                    .frame(width: 120, height: 36)

                HStack(spacing: 8) {
                    // Icono animado de Claude
                    ZStack {
                        Circle()
                            .fill(isActive ? Color.emPrimary : Color.gray.opacity(0.5))
                            .frame(width: 22, height: 22)
                            .scaleEffect(breathScale)

                        Image(systemName: isActive ? "waveform" : "waveform.slash")
                            .font(.system(size: 10))
                            .foregroundStyle(.white)
                    }

                    // Texto de estado
                    Text(isActive ? "Activo" : "Idle")
                        .font(.system(size: 11, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
            .shadow(color: .black.opacity(0.2), radius: 8, y: 3)
            Spacer()
        }
        .onAppear {
            let duration = isActive ? 0.6 : 2.0
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                breathScale = isActive ? 1.2 : 1.04
            }
        }
        .onChange(of: isActive) { _, _ in
            let duration = isActive ? 0.6 : 2.0
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                breathScale = isActive ? 1.2 : 1.04
            }
        }
    }
}

// MARK: - Componentes auxiliares

struct StatItem: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(color)
            Text(value)
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .contentTransition(.numericText())
            Text(label)
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct InfoRow: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(color)
                .frame(width: 22)
            Text(text)
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Vista de instrucciones detalladas

struct ClaudeHelperInstructionsView: View {

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Intro
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Configurar el Helper de Mac")
                            .font(.system(.title2, design: .rounded, weight: .bold))
                        Text("Para que EarlyMind detecte cuando Claude Code está activo en tu Mac, necesitas ejecutar un script helper.")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.secondary)
                    }

                    // Paso a paso
                    VStack(alignment: .leading, spacing: 16) {
                        StepCard(number: 1, title: "Abre Terminal en tu Mac",
                                description: "Busca 'Terminal' en Spotlight (Cmd+Space) o en /Aplicaciones/Utilidades/")
                        StepCard(number: 2, title: "Copia y pega el script",
                                description: "Ve a la vista principal de Claude Code en EarlyMind y copia el script bash")
                        StepCard(number: 3, title: "Ejecuta el script",
                                description: "Pega en Terminal y presiona Enter. El script monitorea procesos 'claude' cada 5 segundos.")
                        StepCard(number: 4, title: "Activa la Live Activity",
                                description: "Toca 'Iniciar Live Activity' en EarlyMind para ver el tracker en el Dynamic Island")
                    }

                    // Nota técnica
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Nota técnica", systemImage: "info.circle")
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                            .foregroundStyle(Color.emPrimary)
                        Text("El script envía peticiones POST a localhost:7891 (solo red local, sin internet). EarlyMind escucha en ese puerto y actualiza la Live Activity en tiempo real.")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    .earlyMindCard()
                }
                .padding(16)
            }
            .navigationTitle("Guía de configuración")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") { dismiss() }
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(Color.emPrimary)
                }
            }
        }
    }
}

struct StepCard: View {
    let number: Int
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.emPrimary)
                    .frame(width: 30, height: 30)
                Text("\(number)")
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
            }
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
    ClaudeTrackerView()
        .environment(AppState())
        .environment(ClaudeCodeMonitor())
}
