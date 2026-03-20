// ColorSystem.swift
// Sistema de colores psicológico para EarlyMind.
//
// Justificación psicológica:
// - Azules suaves (trust, calm): Generan confianza en padres preocupados (Elliot & Maier, 2014)
// - Verdes menta (nurture, growth): Asociados con cuidado y crecimiento infantil
// - Amarillos cálidos (warmth, hope): Optimismo y calidez parental (Hemphill, 1996)
// - Lavanda (gentle, care): Reduce ansiedad en contextos médicos (Lehrner et al., 2000)
// - Rosa suave (mochi): Ternura y conexión emocional con el niño
//
// Paleta WCAG AA compliant (contraste mínimo 4.5:1 en textos)

import SwiftUI

extension Color {

    // MARK: - Colores primarios EarlyMind

    /// Azul confianza — color primario de la app
    static let emPrimary = Color(red: 0.27, green: 0.52, blue: 0.82)

    /// Azul profundo — para texto sobre fondo claro
    static let emPrimaryDark = Color(red: 0.16, green: 0.36, blue: 0.65)

    /// Verde menta — nurturing, crecimiento
    static let emSecondary = Color(red: 0.22, green: 0.72, blue: 0.55)

    /// Verde profundo — para texto
    static let emSecondaryDark = Color(red: 0.12, green: 0.52, blue: 0.38)

    /// Amarillo cálido — esperanza, optimismo
    static let emAccent = Color(red: 0.97, green: 0.78, blue: 0.28)

    /// Rosa Mochi — para mascota y elementos de ternura
    static let emMochi = Color(red: 0.98, green: 0.72, blue: 0.80)

    /// Lavanda suave — calma, cuidado
    static let emLavender = Color(red: 0.70, green: 0.62, blue: 0.92)

    // MARK: - Colores de estado

    /// Verde éxito — Bajo riesgo
    static let emSuccess = Color(red: 0.20, green: 0.70, blue: 0.40)

    /// Naranja advertencia — Riesgo moderado
    static let emWarning = Color(red: 0.95, green: 0.68, blue: 0.20)

    /// Rojo suave alerta — Alto riesgo (menos agresivo que rojo puro)
    static let emError = Color(red: 0.85, green: 0.30, blue: 0.28)

    /// Azul información
    static let emInfo = Color(red: 0.27, green: 0.52, blue: 0.82)

    // MARK: - Fondos y superficies

    /// Fondo principal (Light: crema muy suave, Dark: casi negro)
    static let emBackground = Color("EMBackground")

    /// Superficie de cards (Light: blanco, Dark: gris oscuro)
    static let emSurface = Color("EMSurface")

    /// Fondo secundario (Light: gris muy suave azulado, Dark: gris medio)
    static let emBackgroundSecondary = Color("EMBackgroundSecondary")

    // MARK: - Gradientes psicológicos

    /// Gradiente de confianza para headers
    static let trustGradient = LinearGradient(
        colors: [Color.emPrimary, Color.emLavender],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Gradiente de esperanza para resultado positivo
    static let hopeGradient = LinearGradient(
        colors: [Color.emSecondary, Color.emAccent.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Gradiente cálido para onboarding
    static let warmthGradient = LinearGradient(
        colors: [
            Color(red: 0.96, green: 0.88, blue: 0.96),
            Color(red: 0.88, green: 0.92, blue: 0.98)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Utilidades

    /// Inicializar desde hex
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Modificadores de estilo de card

struct EarlyMindCardStyle: ViewModifier {

    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.background.secondary)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
            )
    }
}

extension View {
    func earlyMindCard(padding: CGFloat = 16) -> some View {
        modifier(EarlyMindCardStyle(padding: padding))
    }
}

// MARK: - Modificador de animación estándar

extension View {
    /// Spring animation estándar de EarlyMind
    func emSpring() -> some View {
        animation(.spring(response: 0.4, dampingFraction: 0.7), value: UUID())
    }
}
