// MedicalDisclaimerView.swift
// Aviso médico obligatorio — se muestra al primer uso y accesible desde Settings.
// Tono: claro, empático, no alarmista. Cumple estándares éticos de apps médicas.
//
// IMPORTANTE: Esta pantalla es OBLIGATORIA para toda app de salud en App Store
// (Guideline 5.1.3: Health & Medical Information)

import SwiftUI

struct MedicalDisclaimerView: View {

    var onAccept: (() -> Void)?
    var isFromSettings: Bool = false

    @Environment(\.dismiss) private var dismiss
    @State private var hasScrolledToBottom = false
    @State private var appearAnimations = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {

                        // Header
                        disclaimerHeader
                            .opacity(appearAnimations ? 1 : 0)
                            .offset(y: appearAnimations ? 0 : 20)

                        // Sección principal
                        disclaimerContent
                            .opacity(appearAnimations ? 1 : 0)
                            .offset(y: appearAnimations ? 0 : 25)

                        // Qué SÍ hace la app
                        whatAppDoes
                            .opacity(appearAnimations ? 1 : 0)
                            .offset(y: appearAnimations ? 0 : 30)

                        // Qué NO hace la app
                        whatAppDoesNot
                            .opacity(appearAnimations ? 1 : 0)
                            .offset(y: appearAnimations ? 0 : 35)

                        // Señales de urgencia
                        urgentSigns
                            .opacity(appearAnimations ? 1 : 0)
                            .offset(y: appearAnimations ? 0 : 40)

                        // Evidencia científica
                        scientificBasis
                            .opacity(appearAnimations ? 1 : 0)
                            .offset(y: appearAnimations ? 0 : 45)

                        // Espacio para el botón
                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .onAppear {
                        hasScrolledToBottom = isFromSettings
                    }
                }
                .simultaneousGesture(
                    DragGesture().onChanged { value in
                        if value.translation.height < -50 {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                hasScrolledToBottom = true
                            }
                        }
                    }
                )

                // Botón de aceptar (sticky en la parte inferior)
                if !isFromSettings {
                    acceptButton
                        .opacity(appearAnimations ? 1 : 0)
                        .offset(y: appearAnimations ? 0 : 20)
                }
            }
            .navigationTitle(isFromSettings ? "Aviso Médico" : "Antes de comenzar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isFromSettings {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Cerrar") { dismiss() }
                            .foregroundStyle(Color.emPrimary)
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appearAnimations = true
            }
        }
    }

    // MARK: - Header

    private var disclaimerHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.emPrimary.opacity(0.1))
                    .frame(width: 80, height: 80)
                Image(systemName: "heart.text.square.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(Color.emPrimary)
                    .symbolEffect(.bounce, value: appearAnimations)
            }

            VStack(spacing: 8) {
                Text("Información importante")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .multilineTextAlignment(.center)

                Text("Lee esto antes de usar EarlyMind")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: - Contenido principal

    private var disclaimerContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "info.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color.emPrimary)
                Text("Esta app es una herramienta de orientación")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
            }

            Text("EarlyMind usa instrumentos de detección validados científicamente (M-CHAT-R/F, CDC Milestones) para ayudarte a identificar señales del desarrollo de tu hijo/a. Los resultados son orientativos — no constituyen un diagnóstico médico.")
                .font(.system(.body, design: .rounded))
                .foregroundStyle(.primary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            Divider()
                .padding(.vertical, 4)

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.subheadline)
                    .foregroundStyle(Color.emWarning)
                    .padding(.top, 1)
                Text("Solo un profesional de la salud especializado (pediatra, neuropediatra, psicólogo infantil) puede realizar un diagnóstico oficial del Trastorno del Espectro Autista.")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(3)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.emPrimary.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.emPrimary.opacity(0.2), lineWidth: 1)
                )
        )
    }

    // MARK: - Qué SÍ hace

    private var whatAppDoes: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Qué puede hacer EarlyMind", systemImage: "checkmark.circle.fill")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Color.emSecondary)

            VStack(alignment: .leading, spacing: 8) {
                DisclaimerBullet(
                    text: "Aplicar el M-CHAT-R/F, el cuestionario de screening más validado mundialmente para detectar señales de ASD en niños de 16 a 30 meses",
                    color: .emSecondary,
                    icon: "checklist.checked"
                )
                DisclaimerBullet(
                    text: "Informarte sobre los hitos de desarrollo esperados según la edad de tu hijo/a (CDC 2022)",
                    color: .emSecondary,
                    icon: "chart.line.uptrend.xyaxis"
                )
                DisclaimerBullet(
                    text: "Ayudarte a registrar comportamientos observados para compartir con el especialista",
                    color: .emSecondary,
                    icon: "book.closed.fill"
                )
                DisclaimerBullet(
                    text: "Orientarte sobre cuándo consultar con un profesional y cómo preparte para esa consulta",
                    color: .emSecondary,
                    icon: "stethoscope"
                )
            }
        }
        .earlyMindCard()
    }

    // MARK: - Qué NO hace

    private var whatAppDoesNot: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Qué NO puede hacer EarlyMind", systemImage: "xmark.circle.fill")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Color.emError)

            VStack(alignment: .leading, spacing: 8) {
                DisclaimerBullet(
                    text: "Diagnosticar el Trastorno del Espectro Autista (ASD) u otras condiciones del neurodesarrollo",
                    color: .emError,
                    icon: "xmark"
                )
                DisclaimerBullet(
                    text: "Reemplazar la evaluación clínica por un profesional de la salud calificado",
                    color: .emError,
                    icon: "xmark"
                )
                DisclaimerBullet(
                    text: "Garantizar que un resultado bajo-riesgo descarte completamente un diagnóstico de ASD",
                    color: .emError,
                    icon: "xmark"
                )
                DisclaimerBullet(
                    text: "Prescribir tratamientos, terapias o intervenciones médicas",
                    color: .emError,
                    icon: "xmark"
                )
            }
        }
        .earlyMindCard()
    }

    // MARK: - Señales de urgencia

    private var urgentSigns: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Consulta inmediata si observas", systemImage: "exclamationmark.shield.fill")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Color.emWarning)

            VStack(alignment: .leading, spacing: 8) {
                DisclaimerBullet(
                    text: "Pérdida de habilidades que el niño/a ya había adquirido (regresión del lenguaje, social o motor)",
                    color: .emWarning, icon: "exclamationmark.triangle.fill"
                )
                DisclaimerBullet(
                    text: "No dice ninguna palabra a los 16 meses o no usa frases de 2 palabras a los 24 meses",
                    color: .emWarning, icon: "exclamationmark.triangle.fill"
                )
                DisclaimerBullet(
                    text: "No señala con el dedo ni responde a su nombre a los 12 meses",
                    color: .emWarning, icon: "exclamationmark.triangle.fill"
                )
                DisclaimerBullet(
                    text: "Preocupación intuitiva de los padres sobre el desarrollo — confía en tu instinto",
                    color: .emWarning, icon: "exclamationmark.triangle.fill"
                )
            }

            Text("No esperes a que el niño/a 'crezca y lo supere'. La intervención temprana marca la diferencia.")
                .font(.system(.caption, design: .rounded, weight: .medium))
                .foregroundStyle(Color.emWarning)
                .padding(.top, 4)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.emWarning.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.emWarning.opacity(0.25), lineWidth: 1)
                )
        )
    }

    // MARK: - Base científica

    private var scientificBasis: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Instrumentos validados utilizados", systemImage: "doc.badge.checkmark")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 6) {
                ScientificReferenceRow(
                    title: "M-CHAT-R/F",
                    detail: "Robins et al. (2014). JAMA Pediatrics. Sensibilidad 87.8%",
                    icon: "checklist"
                )
                ScientificReferenceRow(
                    title: "CDC Milestones 2022",
                    detail: "Learn the Signs. Act Early. Revisados en 2022",
                    icon: "flag.fill"
                )
                ScientificReferenceRow(
                    title: "DSM-5-TR Criterios",
                    detail: "American Psychiatric Association (2022)",
                    icon: "book.fill"
                )
                ScientificReferenceRow(
                    title: "CARS-2 Indicadores",
                    detail: "Schopler et al. (2010). Escala observacional",
                    icon: "magnifyingglass"
                )
            }
        }
        .earlyMindCard()
    }

    // MARK: - Botón de aceptar

    private var acceptButton: some View {
        VStack(spacing: 0) {
            // Gradiente de fade
            LinearGradient(
                colors: [Color(.systemBackground).opacity(0), Color(.systemBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 30)

            VStack(spacing: 10) {
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    onAccept?()
                } label: {
                    Text("Entiendo y acepto continuar")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(Color.emPrimary)
                                .shadow(color: Color.emPrimary.opacity(0.35), radius: 8, y: 3)
                        )
                }

                Text("Al continuar, confirmas haber leído este aviso")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
            .background(Color(.systemBackground))
        }
    }
}

// MARK: - Componentes auxiliares

struct DisclaimerBullet: View {
    let text: String
    let color: Color
    let icon: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
                .frame(width: 16)
                .padding(.top, 2)

            Text(text)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(2)
        }
    }
}

struct ScientificReferenceRow: View {
    let title: String
    let detail: String
    let icon: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 16)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                Text(detail)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Preview

#Preview("Disclaimer — Primer uso") {
    MedicalDisclaimerView(
        onAccept: {},
        isFromSettings: false
    )
}

#Preview("Disclaimer — Settings") {
    MedicalDisclaimerView(isFromSettings: true)
}
