// MCHATFlowView.swift
// Flujo completo del cuestionario M-CHAT-R/F.
// 20 preguntas oficiales con sistema de puntuación calibrado.
// Animaciones de transición entre preguntas, feedback háptico.
// Resultado final con nivel de riesgo y próximos pasos.

import SwiftUI

// MARK: - Estado del flujo M-CHAT-R/F

@Observable
@MainActor
final class MCHATFlowState {

    var answers: [Int: Bool] = [:]          // preguntaId -> respuesta
    var currentQuestionIndex: Int = 0
    var isCompleted: Bool = false
    var result: MCHATResult?

    var currentQuestion: MCHATQuestion {
        MCHATQuestion.officialQuestions[currentQuestionIndex]
    }

    var progress: Double {
        Double(currentQuestionIndex) / Double(MCHATQuestion.officialQuestions.count)
    }

    var answeredCount: Int { answers.count }
    var totalCount: Int { MCHATQuestion.officialQuestions.count }
    var allAnswered: Bool { answers.count == totalCount }

    func answer(_ value: Bool, for childId: UUID) {
        answers[currentQuestion.id] = value

        if currentQuestionIndex < MCHATQuestion.officialQuestions.count - 1 {
            currentQuestionIndex += 1
        } else {
            complete(for: childId)
        }
    }

    func previous() {
        if currentQuestionIndex > 0 {
            currentQuestionIndex -= 1
        }
    }

    private func complete(for childId: UUID) {
        result = MCHATResult(childId: childId, answers: answers)
        isCompleted = true
    }
}

// MARK: - Vista principal del flujo

struct MCHATFlowView: View {

    @Environment(AppState.self) private var appState
    @Environment(ScreeningStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var flowState = MCHATFlowState()
    @State private var questionDirection: Int = 1  // 1 = forward, -1 = backward
    @State private var showExitAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Fondo
                Color(.systemBackground).ignoresSafeArea()

                if flowState.isCompleted, let result = flowState.result {
                    // Vista de resultado
                    MCHATResultView(result: result, onSave: {
                        store.saveScreening(result)
                        dismiss()
                    }, onDismiss: {
                        dismiss()
                    })
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.95)),
                        removal: .opacity
                    ))
                } else {
                    // Vista de preguntas
                    VStack(spacing: 0) {
                        // Header con progreso
                        progressHeader

                        // Pregunta actual
                        questionArea
                            .id(flowState.currentQuestionIndex)
                            .transition(.asymmetric(
                                insertion: .move(edge: questionDirection > 0 ? .trailing : .leading)
                                    .combined(with: .opacity),
                                removal: .move(edge: questionDirection > 0 ? .leading : .trailing)
                                    .combined(with: .opacity)
                            ))

                        // Botones de respuesta
                        answerButtons
                    }
                }
            }
            .navigationTitle("M-CHAT-R/F")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") {
                        showExitAlert = true
                    }
                    .foregroundStyle(.secondary)
                }

                if flowState.currentQuestionIndex > 0 && !flowState.isCompleted {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                questionDirection = -1
                                flowState.previous()
                            }
                        } label: {
                            Image(systemName: "arrow.left.circle")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .alert("¿Salir del screening?", isPresented: $showExitAlert) {
                Button("Continuar", role: .cancel) {}
                Button("Salir", role: .destructive) { dismiss() }
            } message: {
                Text("Tu progreso se perderá. ¿Estás seguro?")
            }
        }
    }

    // MARK: - Header con progreso

    private var progressHeader: some View {
        VStack(spacing: 8) {
            // Barra de progreso
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 6)
                    Capsule()
                        .fill(Color.emPrimary)
                        .frame(width: geo.size.width * flowState.progress, height: 6)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: flowState.progress)
                }
            }
            .frame(height: 6)
            .padding(.horizontal, 20)

            // Contador
            HStack {
                Text("Pregunta \(flowState.currentQuestionIndex + 1) de \(flowState.totalCount)")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: flowState.currentQuestionIndex)

                Spacer()

                // Categoría
                let category = flowState.currentQuestion.category
                Label(category.rawValue, systemImage: category.icon)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(Color(category.color))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 6)

            Divider()
        }
        .padding(.top, 8)
    }

    // MARK: - Área de la pregunta

    private var questionArea: some View {
        VStack(alignment: .leading, spacing: 20) {
            Spacer()

            // Número de pregunta con color de categoría
            let category = flowState.currentQuestion.category
            Text("Pregunta \(flowState.currentQuestion.id)")
                .font(.system(.caption, design: .rounded, weight: .bold))
                .foregroundStyle(Color(category.color))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color(category.color).opacity(0.12), in: Capsule())

            // Texto de la pregunta
            Text(flowState.currentQuestion.text)
                .font(.system(.title3, design: .rounded, weight: .medium))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            // Indicador de ítem de alto riesgo
            if flowState.currentQuestion.isHighRisk {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(Color.emWarning)
                    Text("Ítem de seguimiento prioritario")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundStyle(Color.emWarning)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.emWarning.opacity(0.1), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            Spacer()
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Botones de respuesta

    private var answerButtons: some View {
        VStack(spacing: 12) {
            // Botón SÍ
            answerButton(
                text: "Sí",
                icon: "checkmark.circle.fill",
                color: Color(red: 0.22, green: 0.72, blue: 0.55),
                value: true
            )

            // Botón NO
            answerButton(
                text: "No",
                icon: "xmark.circle.fill",
                color: Color(red: 0.75, green: 0.30, blue: 0.35),
                value: false
            )
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 40)
    }

    private func answerButton(text: String, icon: String, color: Color, value: Bool) -> some View {
        let childId = appState.activeChildProfile?.id ?? UUID()
        let currentAnswer = flowState.answers[flowState.currentQuestion.id]
        let isSelected = currentAnswer == value

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                questionDirection = 1
                flowState.answer(value, for: childId)
            }
            // Haptic fuerte si es ítem de alto riesgo y la respuesta indica riesgo
            if flowState.currentQuestion.isHighRisk && value == flowState.currentQuestion.riskAnswer {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            } else {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? icon : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? .white : color)
                    .symbolEffect(.bounce, value: isSelected)

                Text(text)
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                    .foregroundStyle(isSelected ? .white : .primary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.subheadline)
                        .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? color : Color(.secondarySystemBackground))
                    .shadow(
                        color: isSelected ? color.opacity(0.4) : .clear,
                        radius: 8, y: 3
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Vista de resultado M-CHAT-R/F

struct MCHATResultView: View {

    let result: MCHATResult
    var onSave: (() -> Void)?
    var onDismiss: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @State private var mochiMood: MochiMood = .thinking
    @State private var showDetails = false
    @State private var animateScore = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // Mochi con resultado
                VStack(spacing: 12) {
                    MochiMascot(mood: mochiMood, size: 100)

                    VStack(spacing: 4) {
                        Text(result.riskLevel == .low ? "Resultado tranquilizador" : "Resultado con indicadores")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .multilineTextAlignment(.center)

                        Text("Completado el \(result.completedAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.top, 20)

                // Card de resultado principal
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: result.riskLevel.icon)
                            .font(.system(size: 44))
                            .foregroundStyle(result.riskLevel.color)
                            .symbolEffect(.bounce.up, value: animateScore)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(result.riskLevel.rawValue)
                                .font(.system(.title2, design: .rounded, weight: .bold))
                                .foregroundStyle(result.riskLevel.color)
                            HStack(spacing: 4) {
                                Text("\(result.riskScore)")
                                    .font(.system(.title3, design: .rounded, weight: .bold))
                                    .foregroundStyle(.primary)
                                    .contentTransition(.numericText())
                                    .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.3), value: animateScore)
                                Text("/ 20 respuestas de riesgo")
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                    }

                    Divider()

                    Text(result.riskLevel.description)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .lineSpacing(3)
                }
                .earlyMindCard()
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(result.riskLevel.color.opacity(0.3), lineWidth: 2)
                )

                // Próximos pasos
                nextStepsSection

                // Preguntas de riesgo
                if !result.failedQuestions.isEmpty {
                    failedQuestionsSection
                }

                // Guion para el pediatra
                if result.riskLevel != .low {
                    pediatricScriptCard
                }

                // Disclaimer
                mchatDisclaimerFooter

                // Botones de acción
                actionButtons
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 40)
        }
        .onAppear {
            // Animación de entrada del resultado
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    animateScore = true
                    mochiMood = result.riskLevel == .low ? .happy :
                               result.riskLevel == .medium ? .worried : .worried
                }
                if result.riskLevel == .low {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                } else if result.riskLevel == .high {
                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                }
            }
        }
    }

    // MARK: - Próximos pasos

    private var nextStepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Próximos Pasos", systemImage: "arrow.right.circle.fill")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Color.emPrimary)

            VStack(alignment: .leading, spacing: 10) {
                switch result.riskLevel {
                case .low:
                    NextStepRow(
                        number: 1,
                        text: "Continúa monitoreando el desarrollo con el diario de comportamiento",
                        icon: "book.closed.fill",
                        color: .emSecondary
                    )
                    NextStepRow(
                        number: 2,
                        text: "Repite el M-CHAT-R/F en el próximo control pediátrico (cada 3-6 meses)",
                        icon: "calendar.badge.clock",
                        color: .emPrimary
                    )
                    NextStepRow(
                        number: 3,
                        text: "Sigue los hitos de desarrollo en la sección Desarrollo",
                        icon: "chart.line.uptrend.xyaxis",
                        color: .emAccent
                    )
                case .medium:
                    NextStepRow(
                        number: 1,
                        text: "Agenda una consulta con tu pediatra en los próximos 30 días",
                        icon: "stethoscope",
                        color: .emWarning
                    )
                    NextStepRow(
                        number: 2,
                        text: "Lleva el reporte exportado de esta app a la consulta",
                        icon: "doc.fill",
                        color: .emPrimary
                    )
                    NextStepRow(
                        number: 3,
                        text: "El pediatra puede referirte a un especialista en desarrollo infantil",
                        icon: "person.2.fill",
                        color: .emSecondary
                    )
                case .high:
                    NextStepRow(
                        number: 1,
                        text: "Contacta a tu pediatra HOY para solicitar una evaluación especializada",
                        icon: "phone.fill",
                        color: .emError
                    )
                    NextStepRow(
                        number: 2,
                        text: "Busca un neuropediatra, psicólogo infantil o especialista en ASD",
                        icon: "brain.head.profile",
                        color: .emWarning
                    )
                    NextStepRow(
                        number: 3,
                        text: "La intervención temprana antes de los 3 años tiene el mayor impacto",
                        icon: "clock.badge.checkmark",
                        color: .emPrimary
                    )
                    NextStepRow(
                        number: 4,
                        text: "Recuerda: este screening NO es un diagnóstico. Solo un especialista puede diagnosticar.",
                        icon: "info.circle.fill",
                        color: .secondary
                    )
                }
            }
        }
        .earlyMindCard()
    }

    // MARK: - Guion para el pediatra

    private var pediatricScriptCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Cómo hablar con tu pediatra", systemImage: "stethoscope")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Color.emSecondary)

            Text("Puedes decirle esto a tu médico:")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)

            let script: String = {
                switch result.riskLevel {
                case .medium:
                    return "\"Apliqué el M-CHAT-R/F y obtuve un score de \(result.riskScore)/20. Algunos indicadores están presentes. Tengo el reporte completo. ¿Podría derivarme a un especialista en desarrollo infantil?\""
                case .high:
                    return "\"El M-CHAT-R/F muestra un score de \(result.riskScore)/20 con múltiples indicadores de alerta. Necesito una derivación urgente a un neuropediatra o especialista en ASD.\""
                default:
                    return ""
                }
            }()

            Text(script)
                .font(.system(.subheadline, design: .rounded, weight: .medium))
                .foregroundStyle(.primary)
                .padding(12)
                .background(Color.emSecondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .fixedSize(horizontal: false, vertical: true)
        }
        .earlyMindCard()
    }

    // MARK: - Disclaimer footer

    private var mchatDisclaimerFooter: some View {
        Text("El M-CHAT-R/F es una herramienta de screening. Un resultado de riesgo no significa un diagnóstico de autismo. Solo un profesional especializado puede diagnosticar el Trastorno del Espectro Autista.")
            .font(.system(.caption, design: .rounded))
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.emWarning.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Color.emWarning.opacity(0.25), lineWidth: 1)
                    )
            )
    }

    // MARK: - Preguntas de riesgo

    private var failedQuestionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showDetails.toggle()
                }
            } label: {
                HStack {
                    Label("Ver respuestas de riesgo (\(result.failedQuestions.count))", systemImage: "exclamationmark.triangle.fill")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(Color.emWarning)
                    Spacer()
                    Image(systemName: showDetails ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            if showDetails {
                ForEach(result.failedQuestions) { question in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(question.id).")
                            .font(.system(.caption, design: .rounded, weight: .bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 20)
                        Text(question.text)
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .earlyMindCard()
    }

    // MARK: - Botones de acción

    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Guardar resultado
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                onSave?()
            } label: {
                Label("Guardar resultado", systemImage: "square.and.arrow.down.fill")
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

            // Cerrar
            Button {
                onDismiss?() ?? { dismiss() }()
            } label: {
                Text("Cerrar")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(Color(.secondarySystemBackground))
                    )
            }
        }
        .padding(.bottom, 20)
    }
}

// MARK: - Componentes auxiliares

struct NextStepRow: View {
    let number: Int
    let text: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.12))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(color)
            }
            Text(text)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Preview

#Preview("M-CHAT Flow") {
    MCHATFlowView()
        .environment(AppState())
        .environment(ScreeningStore())
}
