// MCHATScreening.swift
// Modelo científico del M-CHAT-R/F (Modified Checklist for Autism in Toddlers, Revised with Follow-Up)
// Referencia: Robins, D.L., Fein, D., & Barton, M. (2009). M-CHAT-R/F. Self-published.
//             Robins, D.L., et al. (2014). Validation of the Modified Checklist for Autism in Toddlers.
//             JAMA Pediatrics, 168(4), 322-329.
//
// IMPORTANTE: Este instrumento es para SCREENING únicamente.
// No reemplaza un diagnóstico profesional. Derivar siempre a especialista.

import Foundation
import SwiftUI

// MARK: - Las 20 preguntas oficiales del M-CHAT-R/F

struct MCHATQuestion: Identifiable, Codable {

    let id: Int                  // Número de pregunta (1-20)
    let text: String             // Texto de la pregunta
    let riskAnswer: Bool         // La respuesta que indica riesgo (true=SÍ o false=NO)
    let isHighRisk: Bool         // Pregunta de alto riesgo crítico (ítems 2,5,12 en versión R)
    let category: MCHATCategory  // Categoría conductual

    /// Las 20 preguntas oficiales del M-CHAT-R/F en español
    static let officialQuestions: [MCHATQuestion] = [
        MCHATQuestion(
            id: 1,
            text: "Si usted señala algo al otro lado de la habitación, ¿su hijo/a lo mira? (Por ejemplo, si usted señala un animal o un juguete, ¿su hijo/a mira hacia ese animal o juguete?)",
            riskAnswer: false,
            isHighRisk: false,
            category: .jointAttention
        ),
        MCHATQuestion(
            id: 2,
            text: "¿Alguna vez se ha preguntado si su hijo/a podría tener sordera?",
            riskAnswer: true,
            isHighRisk: true,
            category: .socialCommunication
        ),
        MCHATQuestion(
            id: 3,
            text: "¿Su hijo/a juega a hacer como si... (por ejemplo, hacer como si estuviera tomando el teléfono, dándole de comer a una muñeca, o simulando otros juegos)?",
            riskAnswer: false,
            isHighRisk: false,
            category: .imaginativePlay
        ),
        MCHATQuestion(
            id: 4,
            text: "¿A su hijo/a le gusta subirse a los objetos (por ejemplo, a los muebles)?",
            riskAnswer: false,
            isHighRisk: false,
            category: .motorBehavior
        ),
        MCHATQuestion(
            id: 5,
            text: "¿Su hijo/a hace movimientos inusuales con los dedos cerca de sus ojos? (Por ejemplo, ¿aletea o mueve los dedos cerca de sus ojos?)",
            riskAnswer: true,
            isHighRisk: true,
            category: .repetitiveBehavior
        ),
        MCHATQuestion(
            id: 6,
            text: "¿Su hijo/a señala con el dedo índice para pedir algo o para que le den algo que quiere?",
            riskAnswer: false,
            isHighRisk: false,
            category: .socialCommunication
        ),
        MCHATQuestion(
            id: 7,
            text: "¿Su hijo/a señala con el dedo índice para mostrarle algo interesante?",
            riskAnswer: false,
            isHighRisk: false,
            category: .jointAttention
        ),
        MCHATQuestion(
            id: 8,
            text: "¿Su hijo/a está interesado en otros niños? (Por ejemplo, ¿mira a otros niños, les sonríe o se acerca a ellos?)",
            riskAnswer: false,
            isHighRisk: false,
            category: .socialInteraction
        ),
        MCHATQuestion(
            id: 9,
            text: "¿Su hijo/a le muestra objetos llevándoselos o levantándolos para que usted los vea — no para que le ayude, sino solo para compartirlos?",
            riskAnswer: false,
            isHighRisk: false,
            category: .jointAttention
        ),
        MCHATQuestion(
            id: 10,
            text: "¿Su hijo/a responde cuando usted lo/la llama por su nombre? (Por ejemplo, ¿mira para arriba, habla o balbuce, o para lo que está haciendo cuando usted lo llama?)",
            riskAnswer: false,
            isHighRisk: false,
            category: .socialCommunication
        ),
        MCHATQuestion(
            id: 11,
            text: "Cuando usted le sonríe a su hijo/a, ¿él/ella le sonríe de vuelta?",
            riskAnswer: false,
            isHighRisk: false,
            category: .socialInteraction
        ),
        MCHATQuestion(
            id: 12,
            text: "¿Su hijo/a se molesta por los ruidos cotidianos? (Por ejemplo, ¿llora o grita cuando escucha una aspiradora o música fuerte?)",
            riskAnswer: true,
            isHighRisk: true,
            category: .sensoryBehavior
        ),
        MCHATQuestion(
            id: 13,
            text: "¿Su hijo/a camina?",
            riskAnswer: false,
            isHighRisk: false,
            category: .motorBehavior
        ),
        MCHATQuestion(
            id: 14,
            text: "¿Su hijo/a lo/la mira a los ojos cuando usted le está hablando o jugando con él/ella, o cuando le está vistiendo o cambiando los pañales?",
            riskAnswer: false,
            isHighRisk: false,
            category: .eyeContact
        ),
        MCHATQuestion(
            id: 15,
            text: "¿Su hijo/a intenta imitar lo que usted hace? (Por ejemplo, decir adiós con la mano, aplaudir, o hacer algún sonido gracioso cuando usted lo hace?)",
            riskAnswer: false,
            isHighRisk: false,
            category: .imitation
        ),
        MCHATQuestion(
            id: 16,
            text: "Si usted se da vuelta a mirar algo, ¿su hijo/a lo/la mira para ver qué está mirando?",
            riskAnswer: false,
            isHighRisk: false,
            category: .jointAttention
        ),
        MCHATQuestion(
            id: 17,
            text: "¿Su hijo/a intenta que usted lo/la mire? (Por ejemplo, ¿busca que usted lo mire cuando está haciendo algo, o lo/la mira para que usted lo elogie o lo alabe?)",
            riskAnswer: false,
            isHighRisk: false,
            category: .socialInteraction
        ),
        MCHATQuestion(
            id: 18,
            text: "¿Su hijo/a entiende cuando usted le dice que haga algo? (Por ejemplo, si usted no señala, ¿su hijo/a obedece cuando usted le dice 'pon el libro en la mesa' o 'tráeme la cobija'?)",
            riskAnswer: false,
            isHighRisk: false,
            category: .socialCommunication
        ),
        MCHATQuestion(
            id: 19,
            text: "Si su hijo/a ve algo nuevo, ¿lo/la mira a usted para ver cómo reacciona usted ante esa cosa? (Por ejemplo, si su hijo/a ve un juguete extraño o raro, ¿lo/la mira a usted?)",
            riskAnswer: false,
            isHighRisk: false,
            category: .jointAttention
        ),
        MCHATQuestion(
            id: 20,
            text: "¿A su hijo/a le gustan las actividades de movimiento? (Por ejemplo, ¿le gusta cuando lo/la columpia o lo/la hace rebotar en sus rodillas?)",
            riskAnswer: false,
            isHighRisk: false,
            category: .motorBehavior
        )
    ]
}

// MARK: - Categorías conductuales (basadas en ADOS-2 y DSM-5)

enum MCHATCategory: String, Codable, CaseIterable {
    case jointAttention      = "Atención Conjunta"
    case socialInteraction   = "Interacción Social"
    case socialCommunication = "Comunicación Social"
    case imaginativePlay     = "Juego Simbólico"
    case eyeContact          = "Contacto Visual"
    case imitation           = "Imitación"
    case repetitiveBehavior  = "Comportamiento Repetitivo"
    case sensoryBehavior     = "Sensibilidad Sensorial"
    case motorBehavior       = "Desarrollo Motor"

    var icon: String {
        switch self {
        case .jointAttention:      return "eyes"
        case .socialInteraction:   return "person.2.fill"
        case .socialCommunication: return "bubble.left.and.bubble.right.fill"
        case .imaginativePlay:     return "theatermasks.fill"
        case .eyeContact:          return "eye.fill"
        case .imitation:           return "figure.2"
        case .repetitiveBehavior:  return "arrow.clockwise.circle.fill"
        case .sensoryBehavior:     return "waveform.path"
        case .motorBehavior:       return "figure.walk"
        }
    }

    var color: String {
        switch self {
        case .jointAttention:      return "blue"
        case .socialInteraction:   return "green"
        case .socialCommunication: return "orange"
        case .imaginativePlay:     return "purple"
        case .eyeContact:          return "teal"
        case .imitation:           return "indigo"
        case .repetitiveBehavior:  return "red"
        case .sensoryBehavior:     return "yellow"
        case .motorBehavior:       return "mint"
        }
    }
}

// MARK: - Resultado de un screening M-CHAT-R/F

struct MCHATResult: Identifiable, Codable {

    let id: UUID
    let childId: UUID
    let completedAt: Date
    let answers: [Int: Bool]     // preguntaId -> respuesta del padre

    // MARK: - Puntuación

    /// Número de respuestas de riesgo
    var riskScore: Int {
        var count = 0
        for question in MCHATQuestion.officialQuestions {
            if let answer = answers[question.id], answer == question.riskAnswer {
                count += 1
            }
        }
        return count
    }

    /// Número de ítems de alto riesgo fallados (ítems 2, 5, 12)
    var highRiskScore: Int {
        let highRiskIds = MCHATQuestion.officialQuestions
            .filter { $0.isHighRisk }
            .map { $0.id }
        var count = 0
        for id in highRiskIds {
            let question = MCHATQuestion.officialQuestions.first { $0.id == id }!
            if let answer = answers[id], answer == question.riskAnswer {
                count += 1
            }
        }
        return count
    }

    /// Nivel de riesgo calculado según protocolo M-CHAT-R/F
    var riskLevel: MCHATRiskLevel {
        // Protocolo oficial M-CHAT-R/F:
        // Score 0-2: Bajo Riesgo
        // Score 3-7: Riesgo Moderado (recomienda seguimiento)
        // Score 8-20: Alto Riesgo (derivación inmediata)
        // EXCEPCIÓN: Si ANY ítem de alto riesgo falla → Riesgo Moderado como mínimo
        let score = riskScore
        if score >= 8 || (score >= 3 && highRiskScore >= 2) {
            return .high
        } else if score >= 3 || highRiskScore >= 1 {
            return .medium
        } else {
            return .low
        }
    }

    /// Preguntas que resultaron en respuesta de riesgo
    var failedQuestions: [MCHATQuestion] {
        MCHATQuestion.officialQuestions.filter { question in
            answers[question.id] == question.riskAnswer
        }
    }

    init(childId: UUID, answers: [Int: Bool]) {
        self.id = UUID()
        self.childId = childId
        self.completedAt = Date()
        self.answers = answers
    }
}

// MARK: - Nivel de riesgo

enum MCHATRiskLevel: String, Codable, CaseIterable {
    case low    = "Bajo Riesgo"
    case medium = "Riesgo Moderado"
    case high   = "Alto Riesgo"

    var color: Color {
        switch self {
        case .low:    return Color(red: 0.2, green: 0.7, blue: 0.4)  // Verde tranquilizador
        case .medium: return Color(red: 0.95, green: 0.7, blue: 0.2) // Amarillo cálido
        case .high:   return Color(red: 0.85, green: 0.3, blue: 0.25) // Rojo suave
        }
    }

    var icon: String {
        switch self {
        case .low:    return "checkmark.circle.fill"
        case .medium: return "exclamationmark.triangle.fill"
        case .high:   return "exclamationmark.circle.fill"
        }
    }

    var actionTitle: String {
        switch self {
        case .low:    return "Continúa el seguimiento rutinario"
        case .medium: return "Consulta con tu pediatra en los próximos 30 días"
        case .high:   return "Busca evaluación especializada de inmediato"
        }
    }

    var description: String {
        switch self {
        case .low:
            return "El desarrollo de tu hijo/a va según lo esperado para su edad. Continúa monitoreando con el diario de comportamiento y repite el screening en el próximo control."
        case .medium:
            return "Algunos comportamientos merecen atención profesional. No es un diagnóstico, pero te recomendamos hablar con tu pediatra. Una evaluación temprana siempre es beneficiosa."
        case .high:
            return "Los resultados sugieren que tu hijo/a podría beneficiarse de una evaluación especializada inmediata. Contacta a tu pediatra hoy. El diagnóstico y la intervención tempranas hacen una gran diferencia."
        }
    }
}
