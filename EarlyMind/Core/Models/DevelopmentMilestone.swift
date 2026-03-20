// DevelopmentMilestone.swift
// Hitos del desarrollo infantil basados en:
// - CDC "Learn the Signs. Act Early" milestones (2022 revision)
// - WHO Motor Development Milestones
// - DSM-5 developmental benchmarks

import SwiftUI
import Foundation

// MARK: - Hito de desarrollo

struct DevelopmentMilestone: Identifiable, Codable {

    let id: UUID
    let ageGroupMonths: ClosedRange<Int>  // Rango de meses en que se espera
    let domain: MilestoneDomain           // Área de desarrollo
    let description: String               // Descripción del hito
    let isRedFlag: Bool                   // Si NO lograrlo es señal de alerta
    let redFlagDescription: String?       // Qué observar si no lo logra
    let sourceReference: String           // Referencia científica

    init(
        id: UUID = UUID(),
        ageGroupMonths: ClosedRange<Int>,
        domain: MilestoneDomain,
        description: String,
        isRedFlag: Bool = false,
        redFlagDescription: String? = nil,
        sourceReference: String = "CDC Learn the Signs. Act Early (2022)"
    ) {
        self.id = id
        self.ageGroupMonths = ageGroupMonths
        self.domain = domain
        self.description = description
        self.isRedFlag = isRedFlag
        self.redFlagDescription = redFlagDescription
        self.sourceReference = sourceReference
    }
}

// MARK: - Dominios de desarrollo

enum MilestoneDomain: String, Codable, CaseIterable {
    case social           = "Social y Emocional"
    case language         = "Lenguaje y Comunicación"
    case cognitive        = "Cognitivo"
    case motor            = "Motor"
    case selfCare         = "Autocuidado"

    var icon: String {
        switch self {
        case .social:    return "heart.circle.fill"
        case .language:  return "bubble.left.fill"
        case .cognitive: return "brain.head.profile"
        case .motor:     return "figure.child.circle.fill"
        case .selfCare:  return "star.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .social:    return Color(red: 0.9, green: 0.4, blue: 0.4)
        case .language:  return Color(red: 0.3, green: 0.6, blue: 0.9)
        case .cognitive: return Color(red: 0.6, green: 0.4, blue: 0.9)
        case .motor:     return Color(red: 0.3, green: 0.75, blue: 0.55)
        case .selfCare:  return Color(red: 0.95, green: 0.75, blue: 0.25)
        }
    }
}

// MARK: - Registro de hito observado

struct MilestoneObservation: Identifiable, Codable {
    let id: UUID
    let childId: UUID
    let milestoneId: UUID
    let observedAt: Date
    let notes: String?
    let achieved: Bool

    init(childId: UUID, milestoneId: UUID, achieved: Bool, notes: String? = nil) {
        self.id = UUID()
        self.childId = childId
        self.milestoneId = milestoneId
        self.observedAt = Date()
        self.achieved = achieved
        self.notes = notes
    }
}

// MARK: - Hitos oficiales CDC 2022 (selección de señales de alerta clave para ASD)

extension DevelopmentMilestone {

    static let redFlagMilestones: [DevelopmentMilestone] = [

        // 0-6 meses
        DevelopmentMilestone(
            ageGroupMonths: 2...6,
            domain: .social,
            description: "Sonríe de vuelta cuando le sonríen",
            isRedFlag: true,
            redFlagDescription: "No sonreír para los 2 meses es señal de alerta",
            sourceReference: "CDC 2022; DSM-5"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 2...4,
            domain: .social,
            description: "Mira a los ojos de las personas",
            isRedFlag: true,
            redFlagDescription: "Falta de contacto visual puede ser señal temprana",
            sourceReference: "CDC 2022; Baron-Cohen (2000)"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 4...6,
            domain: .language,
            description: "Gorjea y hace sonidos (aah, ooh)",
            isRedFlag: true,
            redFlagDescription: "Sin balbuceo a los 4 meses es señal de alerta",
            sourceReference: "CDC 2022"
        ),

        // 6-12 meses
        DevelopmentMilestone(
            ageGroupMonths: 9...12,
            domain: .social,
            description: "Responde cuando lo llaman por su nombre",
            isRedFlag: true,
            redFlagDescription: "No responder al nombre a los 9 meses es señal de alerta crítica para ASD",
            sourceReference: "CDC 2022; Osterling & Dawson (1994)"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 9...12,
            domain: .social,
            description: "Muestra objetos de interés señalando o alzándolos",
            isRedFlag: true,
            redFlagDescription: "Ausencia de señalar protodeclarativo es predictor temprano de ASD",
            sourceReference: "Baron-Cohen (1989); Charman (2003)"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 6...12,
            domain: .language,
            description: "Balbucea (ba, ma, da)",
            isRedFlag: true,
            redFlagDescription: "Sin balbuceo consonántico a los 12 meses es señal de alerta",
            sourceReference: "CDC 2022"
        ),

        // 12-18 meses
        DevelopmentMilestone(
            ageGroupMonths: 12...15,
            domain: .language,
            description: "Dice al menos 1 palabra con significado",
            isRedFlag: true,
            redFlagDescription: "Sin palabras a los 16 meses requiere evaluación inmediata",
            sourceReference: "CDC 2022; ASHA"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 12...18,
            domain: .social,
            description: "Señala con el dedo índice para mostrar cosas",
            isRedFlag: true,
            redFlagDescription: "No señalar a los 18 meses es señal de alerta para ASD",
            sourceReference: "CDC 2022; M-CHAT-R/F ítem 7"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 12...18,
            domain: .cognitive,
            description: "Imita gestos simples (adiós, aplaudir)",
            isRedFlag: true,
            redFlagDescription: "Ausencia de imitación gestual es marcador temprano de ASD",
            sourceReference: "CDC 2022; Mundy (2016)"
        ),

        // 18-24 meses
        DevelopmentMilestone(
            ageGroupMonths: 18...24,
            domain: .language,
            description: "Dice al menos 2 palabras juntas (más agua, mamá ven)",
            isRedFlag: true,
            redFlagDescription: "Sin frases de 2 palabras a los 24 meses requiere evaluación",
            sourceReference: "CDC 2022"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 18...24,
            domain: .cognitive,
            description: "Juego simbólico simple (dar de comer a muñeca, hablar por teléfono)",
            isRedFlag: true,
            redFlagDescription: "Ausencia de juego simbólico es uno de los predictores más fuertes de ASD",
            sourceReference: "CDC 2022; M-CHAT-R/F ítem 3; Leslie (1987)"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 18...24,
            domain: .social,
            description: "Muestra interés en otros niños",
            isRedFlag: true,
            redFlagDescription: "Falta de interés social es señal de alerta para ASD",
            sourceReference: "CDC 2022; M-CHAT-R/F ítem 8"
        ),

        // 24-36 meses
        DevelopmentMilestone(
            ageGroupMonths: 24...36,
            domain: .language,
            description: "Usa frases de 2-3 palabras regularmente",
            isRedFlag: true,
            redFlagDescription: "Regresión del lenguaje (pérdida de palabras) es señal de alerta crítica",
            sourceReference: "CDC 2022; DSM-5"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 24...36,
            domain: .social,
            description: "Juega con otros niños (no solo al lado de ellos)",
            isRedFlag: false,
            redFlagDescription: "Juego paralelo sin interacción social puede ser señal de alerta",
            sourceReference: "CDC 2022"
        ),
        DevelopmentMilestone(
            ageGroupMonths: 24...36,
            domain: .cognitive,
            description: "Comprende instrucciones de 2 pasos",
            isRedFlag: true,
            redFlagDescription: "Dificultad severa para seguir instrucciones puede indicar retraso",
            sourceReference: "CDC 2022"
        )
    ]
}

// MARK: - Entrada del diario de comportamiento

struct BehaviorLogEntry: Identifiable, Codable {

    let id: UUID
    let childId: UUID
    let date: Date
    let category: BehaviorCategory
    let observation: String
    let notes: String?
    let severity: BehaviorSeverity

    init(
        childId: UUID,
        category: BehaviorCategory,
        observation: String,
        notes: String? = nil,
        severity: BehaviorSeverity = .neutral
    ) {
        self.id = UUID()
        self.childId = childId
        self.date = Date()
        self.category = category
        self.observation = observation
        self.notes = notes
        self.severity = severity
    }
}

enum BehaviorCategory: String, Codable, CaseIterable {
    case eyeContact       = "Contacto Visual"
    case nameResponse     = "Respuesta al Nombre"
    case socialSmile      = "Sonrisa Social"
    case pointing         = "Señalar"
    case imitation        = "Imitación"
    case symbolicPlay     = "Juego Simbólico"
    case language         = "Lenguaje"
    case sensory          = "Sensorial"
    case repetitive       = "Comportamiento Repetitivo"
    case social           = "Interacción Social"
    case motor            = "Motor"
    case other            = "Otro"

    var icon: String {
        switch self {
        case .eyeContact:   return "eye.fill"
        case .nameResponse: return "ear.fill"
        case .socialSmile:  return "face.smiling.fill"
        case .pointing:     return "hand.point.up.fill"
        case .imitation:    return "figure.2"
        case .symbolicPlay: return "theatermasks.fill"
        case .language:     return "bubble.left.fill"
        case .sensory:      return "waveform"
        case .repetitive:   return "arrow.clockwise"
        case .social:       return "person.2.fill"
        case .motor:        return "figure.walk"
        case .other:        return "note.text"
        }
    }
}

enum BehaviorSeverity: String, Codable {
    case positive = "Positivo"
    case neutral  = "Neutro"
    case concern  = "Preocupa"

    var color: Color {
        switch self {
        case .positive: return .green
        case .neutral:  return .blue
        case .concern:  return .orange
        }
    }

    var icon: String {
        switch self {
        case .positive: return "checkmark.circle.fill"
        case .neutral:  return "circle.fill"
        case .concern:  return "exclamationmark.circle.fill"
        }
    }
}
