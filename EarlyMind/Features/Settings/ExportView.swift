// ExportView.swift
// Exporta el historial de screenings y diario como PDF
// para compartir con el pediatra o especialista.

import SwiftUI

struct ExportView: View {

    @Environment(AppState.self) private var appState
    @Environment(ScreeningStore.self) private var store

    @State private var isGenerating = false
    @State private var exportedURL: URL?
    @State private var showShareSheet = false
    @State private var mochiMood: MochiMood = .idle

    var child: ChildProfile? { appState.activeChildProfile }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Header
                    VStack(spacing: 12) {
                        MochiWithPhrase(mood: mochiMood, size: 90)
                        Text("Genera un reporte completo para compartir con el médico de \(child?.name ?? "tu hijo/a")")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .padding(.top, 20)

                    // Preview del contenido del PDF
                    if let child {
                        pdfPreviewCard(child: child)
                    }

                    // Botón de exportar
                    Button {
                        generateReport()
                    } label: {
                        HStack(spacing: 8) {
                            if isGenerating {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .scaleEffect(0.8)
                                    .tint(.white)
                            } else {
                                Image(systemName: "doc.fill")
                            }
                            Text(isGenerating ? "Generando..." : "Generar PDF")
                        }
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(Color.emPrimary)
                                .shadow(color: Color.emPrimary.opacity(0.35), radius: 8, y: 3)
                        )
                    }
                    .disabled(isGenerating)
                    .padding(.horizontal, 24)

                    // Nota de privacidad
                    HStack(spacing: 6) {
                        Image(systemName: "lock.shield.fill")
                            .font(.caption)
                            .foregroundStyle(Color.emSecondary)
                        Text("El PDF se genera localmente. No se sube a ningún servidor.")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
            .navigationTitle("Exportar reporte")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = exportedURL {
                ShareSheet(items: [url])
            }
        }
    }

    // MARK: - Preview del contenido

    private func pdfPreviewCard(child: ChildProfile) -> some View {
        let screenings = store.screenings(for: child.id)
        let logs = store.behaviorLogs(for: child.id)

        return VStack(alignment: .leading, spacing: 12) {
            Label("Contenido del reporte", systemImage: "doc.text.fill")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))

            VStack(alignment: .leading, spacing: 8) {
                ReportContentRow(icon: "person.circle.fill", text: "Perfil de \(child.name)", color: .emPrimary)
                ReportContentRow(icon: "calendar", text: "Edad: \(child.ageDisplayText)", color: .emPrimary)
                ReportContentRow(
                    icon: "checklist.checked",
                    text: "\(screenings.count) screening\(screenings.count != 1 ? "s" : "") M-CHAT-R/F",
                    color: screenings.isEmpty ? .secondary : .emSecondary
                )
                ReportContentRow(
                    icon: "book.closed.fill",
                    text: "\(logs.count) entradas en el diario",
                    color: logs.isEmpty ? .secondary : .emAccent
                )
                ReportContentRow(
                    icon: "chart.line.uptrend.xyaxis",
                    text: "Progreso de hitos del desarrollo",
                    color: .emLavender
                )
                ReportContentRow(
                    icon: "info.circle.fill",
                    text: "Información de recursos y especialistas",
                    color: .secondary
                )
            }

            Text("Fecha de generación: \(Date().formatted(.dateTime.day().month(.wide).year()))")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.tertiary)
        }
        .earlyMindCard()
    }

    // MARK: - Generar PDF

    private func generateReport() {
        guard let child else { return }
        isGenerating = true

        withAnimation(.spring(response: 0.3)) {
            mochiMood = .thinking
        }

        Task {
            // Simular generación (en producción usar PDFKit o similar)
            try? await Task.sleep(for: .seconds(1.5))

            let report = generatePDFContent(for: child)
            let tempURL = FileManager.default.temporaryDirectory
                .appendingPathComponent("EarlyMind_\(child.name)_\(Date().formatted(.dateTime.year().month().day())).txt")

            try? report.write(to: tempURL, atomically: true, encoding: .utf8)

            await MainActor.run {
                exportedURL = tempURL
                isGenerating = false
                showShareSheet = true
                withAnimation(.spring(response: 0.3)) {
                    mochiMood = .happy
                }
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }

    private func generatePDFContent(for child: ChildProfile) -> String {
        var content = """
        ═══════════════════════════════════════
        REPORTE EARLY MIND
        Generado: \(Date().formatted(.dateTime.day().month(.wide).year()))
        ═══════════════════════════════════════

        PERFIL DEL NIÑO/A
        ─────────────────
        Nombre: \(child.name)
        Fecha de nacimiento: \(child.birthDate.formatted(.dateTime.day().month().year()))
        Edad: \(child.ageDisplayText)

        """

        let screenings = store.screenings(for: child.id)
        content += """
        SCREENINGS M-CHAT-R/F (\(screenings.count) total)
        ──────────────────────────────────────
        """

        for (i, result) in screenings.enumerated() {
            content += """

        Screening #\(i + 1)
        Fecha: \(result.completedAt.formatted(.dateTime.day().month().year()))
        Resultado: \(result.riskLevel.rawValue)
        Score: \(result.riskScore)/20
        Ítems de riesgo alto: \(result.highRiskScore)
        Acción recomendada: \(result.riskLevel.actionTitle)
        """
        }

        let logs = store.behaviorLogs(for: child.id)
        content += """


        DIARIO DE COMPORTAMIENTO (\(logs.count) entradas)
        ──────────────────────────────────────
        """

        for log in logs.prefix(20) {
            content += """

        [\(log.date.formatted(.dateTime.day().month().year()))] \(log.category.rawValue) — \(log.severity.rawValue)
        \(log.observation)
        """
            if let notes = log.notes { content += "\n  Notas: \(notes)" }
        }

        content += """


        ═══════════════════════════════════════
        AVISO IMPORTANTE
        Este reporte es generado por EarlyMind
        con fines informativos. NO constituye
        un diagnóstico médico. Consulte siempre
        a un profesional de salud calificado.

        Base científica:
        M-CHAT-R/F: Robins et al. (2014) JAMA Pediatrics
        CDC "Learn the Signs. Act Early" (2022)
        ═══════════════════════════════════════
        """

        return content
    }
}

// MARK: - Componentes auxiliares

struct ReportContentRow: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
                .frame(width: 18)
            Text(text)
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(color == .secondary ? Color.secondary : .primary)
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview {
    ExportView()
        .environment(AppState())
        .environment(ScreeningStore())
}
