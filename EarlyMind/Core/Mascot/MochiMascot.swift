// MochiMascot.swift
// Mascota kawaii voxel/pixel-art "Mochi" — un cerebrito isométrico amigable.
// Dibujada completamente con SwiftUI Canvas (sin image assets).
// Animaciones: breathing idle, blink, bounce, mood states.
// Basada en el estándar de mascota de CLAUDE.md.

import SwiftUI

// MARK: - Estado de ánimo de Mochi

enum MochiMood: String, CaseIterable {
    case idle        // Respirando suavemente
    case happy       // Cuestionario completado
    case encouraging // Motivando al usuario
    case excited     // Celebración / logro
    case thinking    // Procesando / cargando
    case worried     // Cuando hay alertas de riesgo
    case sleeping    // Cuando la app está en reposo

    var eyeExpression: MochiEyeExpression {
        switch self {
        case .idle:        return .normal
        case .happy:       return .happy
        case .encouraging: return .star
        case .excited:     return .xEyes
        case .thinking:    return .halfClosed
        case .worried:     return .concerned
        case .sleeping:    return .closed
        }
    }

    var phrase: String {
        switch self {
        case .idle:
            let phrases = ["¡Hola! Estoy aquí contigo.", "Tu hijo/a es especial.", "Cada momento cuenta.", "Juntos podemos más."]
            return phrases[Int.random(in: 0..<phrases.count)]
        case .happy:
            return "¡Excelente trabajo! Seguimos juntos."
        case .encouraging:
            return "¡Tú puedes! Cada paso importa."
        case .excited:
            return "¡Increíble! ¡Lo lograste!"
        case .thinking:
            return "Analizando los resultados..."
        case .worried:
            return "Estoy aquí. No estás solo/a."
        case .sleeping:
            return "Descansa. Mañana seguimos."
        }
    }
}

enum MochiEyeExpression {
    case normal, happy, star, xEyes, halfClosed, concerned, closed, blink
}

// MARK: - Vista principal de Mochi

struct MochiMascot: View {

    var mood: MochiMood = .idle
    var size: CGFloat = 120

    // Animaciones
    @State private var breathScale: CGFloat = 1.0
    @State private var eyeBlink: Bool = false
    @State private var bounceOffset: CGFloat = 0
    @State private var wiggleAngle: Double = 0

    // Timer para parpadeo
    @State private var blinkTimer: Timer?

    var body: some View {
        ZStack {
            Canvas { context, canvasSize in
                drawMochi(context: context, size: canvasSize)
            }
            .frame(width: size, height: size)
            .scaleEffect(breathScale)
            .offset(y: bounceOffset)
            .rotationEffect(.degrees(wiggleAngle))
        }
        .onAppear {
            startAnimations()
        }
        .onDisappear {
            blinkTimer?.invalidate()
        }
        .onChange(of: mood) { _, newMood in
            handleMoodChange(newMood)
        }
    }

    // MARK: - Dibujo del cerebro isométrico Mochi

    private func drawMochi(context: GraphicsContext, size: CGSize) {
        let cx = size.width / 2
        let cy = size.height / 2
        let s = size.width / 120  // Factor de escala

        // === CUERPO PRINCIPAL (cerebro blob redondeado) ===
        // Color base: rosa cálido con gradiente
        let bodyColor = Color(red: 0.98, green: 0.82, blue: 0.88)
        let bodyHighlight = Color(red: 1.0, green: 0.92, blue: 0.95)
        let bodyShadow = Color(red: 0.88, green: 0.62, blue: 0.72)

        // Sombra base
        let shadowPath = Path { p in
            p.addEllipse(in: CGRect(x: cx - 40*s, y: cy + 32*s, width: 80*s, height: 18*s))
        }
        context.fill(shadowPath, with: .color(Color.black.opacity(0.12)))

        // Cuerpo blob principal
        var bodyPath = Path()
        bodyPath.move(to: CGPoint(x: cx, y: cy - 45*s))
        bodyPath.addCurve(
            to: CGPoint(x: cx + 38*s, y: cy),
            control1: CGPoint(x: cx + 42*s, y: cy - 48*s),
            control2: CGPoint(x: cx + 45*s, y: cy - 20*s)
        )
        bodyPath.addCurve(
            to: CGPoint(x: cx + 15*s, y: cy + 35*s),
            control1: CGPoint(x: cx + 42*s, y: cy + 22*s),
            control2: CGPoint(x: cx + 32*s, y: cy + 38*s)
        )
        bodyPath.addCurve(
            to: CGPoint(x: cx - 15*s, y: cy + 35*s),
            control1: CGPoint(x: cx + 5*s, y: cy + 42*s),
            control2: CGPoint(x: cx - 5*s, y: cy + 42*s)
        )
        bodyPath.addCurve(
            to: CGPoint(x: cx - 38*s, y: cy),
            control1: CGPoint(x: cx - 32*s, y: cy + 38*s),
            control2: CGPoint(x: cx - 42*s, y: cy + 22*s)
        )
        bodyPath.addCurve(
            to: CGPoint(x: cx, y: cy - 45*s),
            control1: CGPoint(x: cx - 45*s, y: cy - 20*s),
            control2: CGPoint(x: cx - 42*s, y: cy - 48*s)
        )
        bodyPath.closeSubpath()

        // Gradiente del cuerpo
        context.fill(bodyPath, with: .color(bodyColor))

        // Highlight superior
        let highlightPath = Path { p in
            p.addEllipse(in: CGRect(x: cx - 18*s, y: cy - 42*s, width: 28*s, height: 18*s))
        }
        context.fill(highlightPath, with: .color(bodyHighlight.opacity(0.7)))

        // === SURCOS DEL CEREBRO (líneas kawaii) ===
        var context2 = context
        let gyriColor = Color(red: 0.88, green: 0.62, blue: 0.72)

        // Surco central
        var gyrus1 = Path()
        gyrus1.move(to: CGPoint(x: cx - 2*s, y: cy - 30*s))
        gyrus1.addCurve(
            to: CGPoint(x: cx - 8*s, y: cy + 10*s),
            control1: CGPoint(x: cx - 18*s, y: cy - 15*s),
            control2: CGPoint(x: cx + 12*s, y: cy - 5*s)
        )
        context2.stroke(gyrus1, with: .color(gyriColor.opacity(0.6)),
                        style: StrokeStyle(lineWidth: 2*s, lineCap: .round))

        // Surco lateral
        var gyrus2 = Path()
        gyrus2.move(to: CGPoint(x: cx + 15*s, y: cy - 25*s))
        gyrus2.addCurve(
            to: CGPoint(x: cx + 20*s, y: cy + 5*s),
            control1: CGPoint(x: cx + 32*s, y: cy - 18*s),
            control2: CGPoint(x: cx + 28*s, y: cy + 2*s)
        )
        context2.stroke(gyrus2, with: .color(gyriColor.opacity(0.5)),
                        style: StrokeStyle(lineWidth: 1.5*s, lineCap: .round))

        // === OJOS ===
        drawEyes(context: context2, cx: cx, cy: cy, s: s)

        // === CACHETES (blush) ===
        let blushLeft = Path { p in
            p.addEllipse(in: CGRect(x: cx - 30*s, y: cy + 2*s, width: 14*s, height: 8*s))
        }
        let blushRight = Path { p in
            p.addEllipse(in: CGRect(x: cx + 16*s, y: cy + 2*s, width: 14*s, height: 8*s))
        }
        context2.fill(blushLeft, with: .color(Color(red: 1.0, green: 0.55, blue: 0.65).opacity(0.45)))
        context2.fill(blushRight, with: .color(Color(red: 1.0, green: 0.55, blue: 0.65).opacity(0.45)))

        // === BOCA según mood ===
        drawMouth(context: context2, cx: cx, cy: cy, s: s)

        // === PIERNAS pequeñas (voxel style) ===
        let legColor = Color(red: 0.93, green: 0.70, blue: 0.78)
        let legLeft = Path { p in
            p.addRoundedRect(
                in: CGRect(x: cx - 22*s, y: cy + 30*s, width: 12*s, height: 12*s),
                cornerSize: CGSize(width: 4*s, height: 4*s)
            )
        }
        let legRight = Path { p in
            p.addRoundedRect(
                in: CGRect(x: cx + 10*s, y: cy + 30*s, width: 12*s, height: 12*s),
                cornerSize: CGSize(width: 4*s, height: 4*s)
            )
        }
        context2.fill(legLeft, with: .color(legColor))
        context2.fill(legRight, with: .color(legColor))

        // Zapatos
        let shoeColor = Color(red: 0.55, green: 0.35, blue: 0.65)
        let shoeLeft = Path { p in
            p.addRoundedRect(
                in: CGRect(x: cx - 24*s, y: cy + 38*s, width: 16*s, height: 8*s),
                cornerSize: CGSize(width: 4*s, height: 4*s)
            )
        }
        let shoeRight = Path { p in
            p.addRoundedRect(
                in: CGRect(x: cx + 8*s, y: cy + 38*s, width: 16*s, height: 8*s),
                cornerSize: CGSize(width: 4*s, height: 4*s)
            )
        }
        context2.fill(shoeLeft, with: .color(shoeColor))
        context2.fill(shoeRight, with: .color(shoeColor))

        // === BRILLITOS kawaii ===
        if mood == .excited || mood == .happy {
            drawSparkles(context: context2, cx: cx, cy: cy, s: s)
        }
    }

    // MARK: - Ojos

    private func drawEyes(context: GraphicsContext, cx: CGFloat, cy: CGFloat, s: CGFloat) {
        let expression = eyeBlink ? .blink : mood.eyeExpression

        let leftEyeCenter = CGPoint(x: cx - 12*s, y: cy - 8*s)
        let rightEyeCenter = CGPoint(x: cx + 12*s, y: cy - 8*s)

        switch expression {
        case .normal:
            drawNormalEye(context: context, center: leftEyeCenter, s: s)
            drawNormalEye(context: context, center: rightEyeCenter, s: s)
        case .happy:
            drawHappyEye(context: context, center: leftEyeCenter, s: s)
            drawHappyEye(context: context, center: rightEyeCenter, s: s)
        case .blink, .closed:
            drawClosedEye(context: context, center: leftEyeCenter, s: s)
            drawClosedEye(context: context, center: rightEyeCenter, s: s)
        case .halfClosed:
            drawHalfClosedEye(context: context, center: leftEyeCenter, s: s)
            drawHalfClosedEye(context: context, center: rightEyeCenter, s: s)
        case .concerned:
            drawConcernedEye(context: context, center: leftEyeCenter, s: s, isLeft: true)
            drawConcernedEye(context: context, center: rightEyeCenter, s: s, isLeft: false)
        case .star:
            drawStarEye(context: context, center: leftEyeCenter, s: s)
            drawStarEye(context: context, center: rightEyeCenter, s: s)
        case .xEyes:
            drawXEye(context: context, center: leftEyeCenter, s: s)
            drawXEye(context: context, center: rightEyeCenter, s: s)
        }
    }

    private func drawNormalEye(context: GraphicsContext, center: CGPoint, s: CGFloat) {
        // Blanco del ojo
        let white = Path { p in p.addEllipse(in: CGRect(x: center.x - 6*s, y: center.y - 6*s, width: 12*s, height: 12*s)) }
        context.fill(white, with: .color(.white))
        // Iris
        let iris = Path { p in p.addEllipse(in: CGRect(x: center.x - 4*s, y: center.y - 4*s, width: 8*s, height: 8*s)) }
        context.fill(iris, with: .color(Color(red: 0.2, green: 0.15, blue: 0.3)))
        // Brillo
        let shine = Path { p in p.addEllipse(in: CGRect(x: center.x - 1*s, y: center.y - 3*s, width: 3*s, height: 3*s)) }
        context.fill(shine, with: .color(.white))
    }

    private func drawHappyEye(context: GraphicsContext, center: CGPoint, s: CGFloat) {
        var p = Path()
        p.move(to: CGPoint(x: center.x - 6*s, y: center.y))
        p.addQuadCurve(to: CGPoint(x: center.x + 6*s, y: center.y),
                       control: CGPoint(x: center.x, y: center.y - 7*s))
        context.stroke(p, with: .color(Color(red: 0.2, green: 0.15, blue: 0.3)),
                       style: StrokeStyle(lineWidth: 2.5*s, lineCap: .round))
    }

    private func drawClosedEye(context: GraphicsContext, center: CGPoint, s: CGFloat) {
        var p = Path()
        p.move(to: CGPoint(x: center.x - 6*s, y: center.y))
        p.addLine(to: CGPoint(x: center.x + 6*s, y: center.y))
        context.stroke(p, with: .color(Color(red: 0.2, green: 0.15, blue: 0.3)),
                       style: StrokeStyle(lineWidth: 2*s, lineCap: .round))
    }

    private func drawHalfClosedEye(context: GraphicsContext, center: CGPoint, s: CGFloat) {
        let white = Path { p in p.addEllipse(in: CGRect(x: center.x - 6*s, y: center.y - 3*s, width: 12*s, height: 8*s)) }
        context.fill(white, with: .color(.white))
        let iris = Path { p in p.addEllipse(in: CGRect(x: center.x - 3*s, y: center.y - 2*s, width: 6*s, height: 6*s)) }
        context.fill(iris, with: .color(Color(red: 0.2, green: 0.15, blue: 0.3)))
        // Párpado superior
        var lid = Path()
        lid.move(to: CGPoint(x: center.x - 7*s, y: center.y - 2*s))
        lid.addLine(to: CGPoint(x: center.x + 7*s, y: center.y - 2*s))
        context.stroke(lid, with: .color(Color(red: 0.88, green: 0.62, blue: 0.72)),
                       style: StrokeStyle(lineWidth: 5*s, lineCap: .round))
    }

    private func drawConcernedEye(context: GraphicsContext, center: CGPoint, s: CGFloat, isLeft: Bool) {
        drawNormalEye(context: context, center: center, s: s)
        // Ceja preocupada
        var eyebrow = Path()
        let eyebrowY = center.y - 9*s
        if isLeft {
            eyebrow.move(to: CGPoint(x: center.x - 5*s, y: eyebrowY))
            eyebrow.addLine(to: CGPoint(x: center.x + 5*s, y: eyebrowY - 3*s))
        } else {
            eyebrow.move(to: CGPoint(x: center.x - 5*s, y: eyebrowY - 3*s))
            eyebrow.addLine(to: CGPoint(x: center.x + 5*s, y: eyebrowY))
        }
        context.stroke(eyebrow, with: .color(Color(red: 0.75, green: 0.45, blue: 0.55)),
                       style: StrokeStyle(lineWidth: 2*s, lineCap: .round))
    }

    private func drawStarEye(context: GraphicsContext, center: CGPoint, s: CGFloat) {
        // Estrella simple de 4 puntas
        let starColor = Color(red: 1.0, green: 0.8, blue: 0.2)
        let points: [CGPoint] = [
            CGPoint(x: center.x, y: center.y - 6*s),
            CGPoint(x: center.x + 2*s, y: center.y - 2*s),
            CGPoint(x: center.x + 6*s, y: center.y),
            CGPoint(x: center.x + 2*s, y: center.y + 2*s),
            CGPoint(x: center.x, y: center.y + 6*s),
            CGPoint(x: center.x - 2*s, y: center.y + 2*s),
            CGPoint(x: center.x - 6*s, y: center.y),
            CGPoint(x: center.x - 2*s, y: center.y - 2*s),
        ]
        var star = Path()
        star.move(to: points[0])
        for pt in points.dropFirst() { star.addLine(to: pt) }
        star.closeSubpath()
        context.fill(star, with: .color(starColor))
    }

    private func drawXEye(context: GraphicsContext, center: CGPoint, s: CGFloat) {
        var x1 = Path()
        x1.move(to: CGPoint(x: center.x - 5*s, y: center.y - 5*s))
        x1.addLine(to: CGPoint(x: center.x + 5*s, y: center.y + 5*s))
        var x2 = Path()
        x2.move(to: CGPoint(x: center.x + 5*s, y: center.y - 5*s))
        x2.addLine(to: CGPoint(x: center.x - 5*s, y: center.y + 5*s))
        let xStyle = StrokeStyle(lineWidth: 2.5*s, lineCap: .round)
        context.stroke(x1, with: .color(Color(red: 0.2, green: 0.15, blue: 0.3)), style: xStyle)
        context.stroke(x2, with: .color(Color(red: 0.2, green: 0.15, blue: 0.3)), style: xStyle)
    }

    // MARK: - Boca

    private func drawMouth(context: GraphicsContext, cx: CGFloat, cy: CGFloat, s: CGFloat) {
        var mouth = Path()
        switch mood {
        case .idle, .thinking, .sleeping:
            mouth.move(to: CGPoint(x: cx - 8*s, y: cy + 12*s))
            mouth.addQuadCurve(to: CGPoint(x: cx + 8*s, y: cy + 12*s),
                               control: CGPoint(x: cx, y: cy + 18*s))
        case .happy, .excited, .encouraging:
            mouth.move(to: CGPoint(x: cx - 10*s, y: cy + 10*s))
            mouth.addQuadCurve(to: CGPoint(x: cx + 10*s, y: cy + 10*s),
                               control: CGPoint(x: cx, y: cy + 22*s))
        case .worried:
            mouth.move(to: CGPoint(x: cx - 8*s, y: cy + 16*s))
            mouth.addQuadCurve(to: CGPoint(x: cx + 8*s, y: cy + 16*s),
                               control: CGPoint(x: cx, y: cy + 10*s))
        }
        context.stroke(mouth, with: .color(Color(red: 0.65, green: 0.30, blue: 0.45)),
                       style: StrokeStyle(lineWidth: 2*s, lineCap: .round))

        // Dientes en estados felices
        if mood == .happy || mood == .excited {
            let teethColor = Color.white
            let teeth = Path { p in
                p.addRoundedRect(
                    in: CGRect(x: cx - 6*s, y: cy + 12*s, width: 12*s, height: 5*s),
                    cornerSize: CGSize(width: 2*s, height: 2*s)
                )
            }
            context.fill(teeth, with: .color(teethColor))
        }
    }

    // MARK: - Brillitos kawaii

    private func drawSparkles(context: GraphicsContext, cx: CGFloat, cy: CGFloat, s: CGFloat) {
        let sparkleColor = Color(red: 1.0, green: 0.85, blue: 0.3)
        let sparklePositions: [(CGFloat, CGFloat, CGFloat)] = [
            (-48, -30, 0.9), (48, -35, 1.0), (-42, 15, 0.7), (50, 10, 0.8)
        ]
        for (dx, dy, opacity) in sparklePositions {
            drawSparkle(context: context, at: CGPoint(x: cx + dx*s, y: cy + dy*s),
                       size: 6*s*opacity, color: sparkleColor.opacity(opacity))
        }
    }

    private func drawSparkle(context: GraphicsContext, at point: CGPoint, size: CGFloat, color: Color) {
        var star = Path()
        let offsets: [(CGFloat, CGFloat)] = [(0, -1), (0.29, -0.29), (1, 0), (0.29, 0.29),
                                              (0, 1), (-0.29, 0.29), (-1, 0), (-0.29, -0.29)]
        for (i, offset) in offsets.enumerated() {
            let r = i % 2 == 0 ? size : size * 0.4
            let pt = CGPoint(x: point.x + offset.0 * r, y: point.y + offset.1 * r)
            if i == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
        }
        star.closeSubpath()
        context.fill(star, with: .color(color))
    }

    // MARK: - Animaciones

    private func startAnimations() {
        // Breathing animation
        withAnimation(
            .easeInOut(duration: 2.2)
            .repeatForever(autoreverses: true)
        ) {
            breathScale = 1.04
        }

        // Floating animation
        withAnimation(
            .easeInOut(duration: 1.8)
            .repeatForever(autoreverses: true)
        ) {
            bounceOffset = -4
        }

        // Parpadeo aleatorio
        scheduleNextBlink()
    }

    private func scheduleNextBlink() {
        let delay = Double.random(in: 2.5...6.0)
        blinkTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { _ in
            Task { @MainActor in
                // Parpadeo
                withAnimation(.easeInOut(duration: 0.08)) {
                    eyeBlink = true
                }
                try? await Task.sleep(nanoseconds: 120_000_000)
                withAnimation(.easeInOut(duration: 0.08)) {
                    eyeBlink = false
                }
                scheduleNextBlink()
            }
        }
    }

    private func handleMoodChange(_ newMood: MochiMood) {
        // Bounce al cambiar de mood
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            bounceOffset = -15
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                bounceOffset = -4
            }
        }

        // Wiggle para estados excited
        if newMood == .excited {
            withAnimation(.spring(response: 0.15, dampingFraction: 0.3).repeatCount(4, autoreverses: true)) {
                wiggleAngle = 8
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.spring()) {
                    wiggleAngle = 0
                }
            }
        }
    }
}

// MARK: - Variante con texto de frase

struct MochiWithPhrase: View {

    var mood: MochiMood = .idle
    var size: CGFloat = 100
    @State private var showPhrase: Bool = false

    var body: some View {
        VStack(spacing: 12) {
            MochiMascot(mood: mood, size: size)

            if showPhrase {
                Text(mood.phrase)
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    showPhrase = true
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("Mochi Mascot") {
    VStack(spacing: 30) {
        HStack(spacing: 20) {
            ForEach([MochiMood.idle, .happy, .worried, .excited], id: \.rawValue) { mood in
                VStack {
                    MochiMascot(mood: mood, size: 80)
                    Text(mood.rawValue)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        MochiWithPhrase(mood: .encouraging, size: 120)
    }
    .padding()
}
