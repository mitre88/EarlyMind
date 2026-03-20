// EarlyMindLiveActivityWidget.swift
// Widget Extension para Live Activities del tracker de Claude Code.
// Soporta Dynamic Island (compact, minimal, expanded) y Lock Screen.
// Target: iOS 17+ con ActivityKit.
//
// NOTA: ClaudeTrackerAttributes se define AQUÍ también porque la extensión
// no puede importar el target principal. Debe mantenerse sincronizada con
// ClaudeCodeMonitor.swift en el target principal.

import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - Atributos de la Live Activity (duplicados del target principal para la extensión)

/// Atributos de la Live Activity del tracker de Claude Code.
/// IMPORTANTE: mantener sincronizado con la definición en ClaudeCodeMonitor.swift
struct ClaudeTrackerAttributes: ActivityAttributes {

    /// Estado dinámico que cambia durante la actividad
    struct ContentState: Codable, Hashable {
        var isActive: Bool
        var lastUpdate: Date

        var statusText: String {
            isActive ? "Claude está trabajando..." : "Claude en reposo"
        }
    }

    /// Atributo estático (no cambia durante la actividad)
    let sessionStartDate: Date
}

// MARK: - Widget principal

@main
struct EarlyMindLiveActivityBundle: WidgetBundle {
    var body: some Widget {
        ClaudeTrackerWidget()
    }
}

struct ClaudeTrackerWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ClaudeTrackerAttributes.self) { context in
            // Vista de Lock Screen / Notificación expandida
            LockScreenLiveActivityView(context: context)
                .activityBackgroundTint(.black.opacity(0.85))
                .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                // MARK: - Expanded (cuando el usuario toca)
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        ClaudePulsingDot(isActive: context.state.isActive)
                        Text("Claude Code")
                            .font(.system(.caption, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }

                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.isActive ? "Activo" : "Idle")
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundStyle(context.state.isActive ? Color(red: 0.3, green: 0.9, blue: 0.6) : .gray)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill((context.state.isActive ? Color(red: 0.3, green: 0.9, blue: 0.6) : Color.gray).opacity(0.2))
                        )
                }

                DynamicIslandExpandedRegion(.center) {
                    HStack(spacing: 8) {
                        // Mini cerebro de Mochi
                        ZStack {
                            Circle()
                                .fill(context.state.isActive ? Color(red: 0.27, green: 0.52, blue: 0.82).opacity(0.3) : Color.gray.opacity(0.2))
                                .frame(width: 32, height: 32)
                            Image(systemName: context.state.isActive ? "brain.head.profile" : "brain")
                                .font(.subheadline)
                                .foregroundStyle(context.state.isActive ? Color(red: 0.27, green: 0.52, blue: 0.82) : .gray)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(context.state.statusText)
                                .font(.system(.caption2, design: .rounded, weight: .medium))
                                .foregroundStyle(.white)
                            Text("EarlyMind · \(context.state.lastUpdate, style: .relative)")
                                .font(.system(size: 9, design: .rounded))
                                .foregroundStyle(.gray)
                        }
                    }
                }

                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Label("localhost:7891", systemImage: "network")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(.gray)
                        Spacer()
                        Text(context.state.isActive ? "⚡ Procesando" : "💤 Esperando")
                            .font(.system(size: 10, design: .rounded))
                            .foregroundStyle(context.state.isActive ? Color(red: 1.0, green: 0.78, blue: 0.28) : .gray)
                    }
                }

            } compactLeading: {
                // MARK: - Compact Leading (siempre visible)
                ClaudePulsingDot(isActive: context.state.isActive)

            } compactTrailing: {
                // MARK: - Compact Trailing
                Image(systemName: context.state.isActive ? "waveform" : "waveform.slash")
                    .font(.system(size: 12))
                    .foregroundStyle(context.state.isActive ? Color(red: 0.3, green: 0.9, blue: 0.6) : .gray)
                    .symbolEffect(
                        .variableColor.iterative,
                        isActive: context.state.isActive
                    )

            } minimal: {
                // MARK: - Minimal (cuando compite con otra Live Activity)
                Image(systemName: context.state.isActive ? "brain.head.profile" : "brain")
                    .font(.system(size: 10))
                    .foregroundStyle(context.state.isActive ? Color(red: 0.27, green: 0.52, blue: 0.82) : .gray)
            }
            .widgetURL(URL(string: "earlymind://claude"))
            .keylineTint(context.state.isActive ? Color(red: 0.27, green: 0.52, blue: 0.82) : .gray)
        }
    }
}

// MARK: - Lock Screen View

struct LockScreenLiveActivityView: View {
    let context: ActivityViewContext<ClaudeTrackerAttributes>

    var body: some View {
        HStack(spacing: 14) {
            // Icono animado
            ZStack {
                Circle()
                    .fill(context.state.isActive ?
                          Color(red: 0.27, green: 0.52, blue: 0.82).opacity(0.3) :
                          Color.gray.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: context.state.isActive ? "brain.head.profile" : "brain")
                    .font(.title3)
                    .foregroundStyle(context.state.isActive ?
                                    Color(red: 0.27, green: 0.52, blue: 0.82) : .gray)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("EarlyMind · Claude Code")
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                Text(context.state.statusText)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.gray)
                Text("Actualizado: \(context.state.lastUpdate, style: .relative)")
                    .font(.system(size: 9, design: .rounded))
                    .foregroundStyle(Color.gray.opacity(0.7))
            }

            Spacer()

            // Indicador de estado
            VStack(spacing: 3) {
                Circle()
                    .fill(context.state.isActive ?
                          Color(red: 0.3, green: 0.9, blue: 0.6) : Color.gray.opacity(0.4))
                    .frame(width: 10, height: 10)
                Text(context.state.isActive ? "ON" : "OFF")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(context.state.isActive ?
                                    Color(red: 0.3, green: 0.9, blue: 0.6) : .gray)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Punto pulsante de Claude

struct ClaudePulsingDot: View {
    let isActive: Bool

    @State private var scale: CGFloat = 1.0

    var body: some View {
        ZStack {
            if isActive {
                Circle()
                    .fill(Color(red: 0.3, green: 0.9, blue: 0.6).opacity(0.3))
                    .frame(width: 14, height: 14)
                    .scaleEffect(scale)
            }

            Circle()
                .fill(isActive ? Color(red: 0.3, green: 0.9, blue: 0.6) : Color.gray.opacity(0.5))
                .frame(width: 8, height: 8)
        }
        .onAppear {
            if isActive {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                    scale = 1.6
                }
            }
        }
        .onChange(of: isActive) { _, active in
            if active {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                    scale = 1.6
                }
            } else {
                withAnimation { scale = 1.0 }
            }
        }
    }
}

// MARK: - Preview

extension ClaudeTrackerAttributes {
    fileprivate static var preview: ClaudeTrackerAttributes {
        ClaudeTrackerAttributes(sessionStartDate: Date())
    }
}

extension ClaudeTrackerAttributes.ContentState {
    fileprivate static var active: ClaudeTrackerAttributes.ContentState {
        ClaudeTrackerAttributes.ContentState(isActive: true, lastUpdate: Date())
    }
    fileprivate static var idle: ClaudeTrackerAttributes.ContentState {
        ClaudeTrackerAttributes.ContentState(isActive: false, lastUpdate: Date())
    }
}

#Preview("Notification — Active", as: .content, using: ClaudeTrackerAttributes.preview) {
    ClaudeTrackerWidget()
} contentStates: {
    ClaudeTrackerAttributes.ContentState.active
    ClaudeTrackerAttributes.ContentState.idle
}
