// AgeBasedScreeningView.swift
// Flujo de screening adaptativo por edad del niño (1 a 6 años).
//
// Instrumentos científicos incorporados:
// - M-CHAT-R/F (Robins et al. 2014) — 16 a 30 meses
// - CDC "Learn the Signs. Act Early" (2022) — señales de alerta por edad
// - CARS-2 indicadores observacionales — 2 a 6 años
// - ASQ-3 dominios de desarrollo — todos los grupos de edad
// - DSM-5-TR criterios de alerta para ASD
//
// Algoritmo de semaforización:
// Verde (0-2 alertas): Desarrollo típico, seguimiento rutinario
// Amarillo (3-5 alertas): Indicadores presentes, consulta recomendada
// Rojo (6+ alertas): Múltiples indicadores, derivación urgente

import SwiftUI

// MARK: - Modelo de pregunta adaptativa

struct AgeScreeningQuestion: Identifiable {
    let id: Int
    let text: String
    let explanation: String           // Explicación para el padre
    let domain: MCHATCategory
    let ageRange: ClosedRange<Int>    // Meses aplicables
    let riskAnswer: Bool              // Respuesta que indica riesgo
    let weight: Int                   // Peso en el score (1 = normal, 2 = alto riesgo)
    let source: String                // Referencia científica

    // Si riskAnswer == false → "No" indica riesgo → el padre responde "¿Lo hace?"
    // Si riskAnswer == true → "Sí" indica riesgo → el padre responde "¿Presenta esto?"

    var promptStyle: QuestionPromptStyle {
        riskAnswer ? .presenceOfConcern : .absenceOfSkill
    }
}

enum QuestionPromptStyle {
    case absenceOfSkill     // "¿Hace esto tu hijo/a?" — No = riesgo
    case presenceOfConcern  // "¿Observas esto en tu hijo/a?" — Sí = riesgo
}

// MARK: - Preguntas por grupo de edad

extension AgeScreeningQuestion {

    // 12 a 18 meses — señales de alerta tempranas + M-CHAT-R items clave
    static let questions12to18: [AgeScreeningQuestion] = [
        AgeScreeningQuestion(
            id: 1,
            text: "¿Tu hijo/a responde cuando lo/la llamas por su nombre?",
            explanation: "A los 12 meses la mayoría de los niños giran la cabeza o vocalizan cuando escuchan su nombre.",
            domain: .socialCommunication,
            ageRange: 12...18,
            riskAnswer: false,
            weight: 2,
            source: "M-CHAT-R/F ítem 10; CDC 2022; Osterling & Dawson (1994)"
        ),
        AgeScreeningQuestion(
            id: 2,
            text: "¿Tu hijo/a señala con el dedo índice para mostrar cosas interesantes?",
            explanation: "Señalar para compartir interés (pointing protodeclarativo) es uno de los predictores más tempranos y confiables de desarrollo típico.",
            domain: .jointAttention,
            ageRange: 12...18,
            riskAnswer: false,
            weight: 2,
            source: "M-CHAT-R/F ítem 7; Baron-Cohen (1989); CDC 2022"
        ),
        AgeScreeningQuestion(
            id: 3,
            text: "¿Tu hijo/a mira hacia donde señalas cuando apuntas a algo al otro lado de la habitación?",
            explanation: "La atención conjunta — seguir el gesto de otro — es una habilidad social fundamental que emerge entre los 9 y 14 meses.",
            domain: .jointAttention,
            ageRange: 12...18,
            riskAnswer: false,
            weight: 2,
            source: "M-CHAT-R/F ítem 1; Mundy (2016)"
        ),
        AgeScreeningQuestion(
            id: 4,
            text: "¿Tu hijo/a le sonríe cuando tú le sonríes?",
            explanation: "La sonrisa social recíproca es una habilidad social que aparece alrededor de los 2 meses. Su ausencia o debilidad es señal de alerta.",
            domain: .socialInteraction,
            ageRange: 12...18,
            riskAnswer: false,
            weight: 1,
            source: "M-CHAT-R/F ítem 11; CDC 2022"
        ),
        AgeScreeningQuestion(
            id: 5,
            text: "¿Tu hijo/a imita gestos simples como decir adiós con la mano o aplaudir?",
            explanation: "La imitación es fundamental para el aprendizaje social. Los niños típicamente imitan gestos simples hacia los 12 meses.",
            domain: .imitation,
            ageRange: 12...18,
            riskAnswer: false,
            weight: 1,
            source: "M-CHAT-R/F ítem 15; CDC 2022"
        ),
        AgeScreeningQuestion(
            id: 6,
            text: "¿Tu hijo/a está interesado en otros niños — los mira, les sonríe o intenta acercarse?",
            explanation: "El interés social hacia otros niños es un indicador del desarrollo de las habilidades sociales.",
            domain: .socialInteraction,
            ageRange: 12...18,
            riskAnswer: false,
            weight: 1,
            source: "M-CHAT-R/F ítem 8; CDC 2022"
        ),
        AgeScreeningQuestion(
            id: 7,
            text: "¿Tu hijo/a balbucea o dice al menos 1-2 palabras con significado?",
            explanation: "Para los 12 meses la mayoría de los niños dicen 'mamá' o 'papá' con significado. Para los 16 meses deben tener al menos 1 palabra.",
            domain: .socialCommunication,
            ageRange: 12...18,
            riskAnswer: false,
            weight: 2,
            source: "CDC 2022; ASHA; DSM-5-TR"
        ),
        AgeScreeningQuestion(
            id: 8,
            text: "¿Observas movimientos repetitivos inusuales como aletear las manos, girar objetos o balancearse?",
            explanation: "Los movimientos repetitivos o estereotipados (stimming) son una de las características de conducta del ASD. Su presencia merece evaluación.",
            domain: .repetitiveBehavior,
            ageRange: 12...18,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 9,
            text: "¿Tu hijo/a se molesta mucho con ruidos cotidianos como la aspiradora, música o el secador?",
            explanation: "La hipersensibilidad sensorial al sonido puede ser señal de procesamiento sensorial atípico, frecuente en el ASD.",
            domain: .sensoryBehavior,
            ageRange: 12...18,
            riskAnswer: true,
            weight: 1,
            source: "M-CHAT-R/F ítem 12; DSM-5-TR Criterio B4"
        ),
        AgeScreeningQuestion(
            id: 10,
            text: "¿Tu hijo/a te mira a los ojos mientras juegan, le hablas o le cambias el pañal?",
            explanation: "El contacto visual es fundamental para la comunicación social. Los bebés típicamente establecen contacto visual desde los primeros meses.",
            domain: .eyeContact,
            ageRange: 12...18,
            riskAnswer: false,
            weight: 2,
            source: "M-CHAT-R/F ítem 14; Osterling & Dawson (1994)"
        )
    ]

    // 18 a 30 meses — M-CHAT-R/F completo + señales adicionales
    static let questions18to30: [AgeScreeningQuestion] = [
        AgeScreeningQuestion(
            id: 1,
            text: "¿Tu hijo/a responde de forma consistente cuando lo/la llamas por su nombre?",
            explanation: "A los 18 meses el niño debe responder de forma confiable a su nombre, incluso cuando está concentrado en otra actividad.",
            domain: .socialCommunication,
            ageRange: 18...30,
            riskAnswer: false,
            weight: 2,
            source: "M-CHAT-R/F ítem 10"
        ),
        AgeScreeningQuestion(
            id: 2,
            text: "¿Tu hijo/a usa frases de al menos 2 palabras? (Ej: 'más leche', 'mamá ven')",
            explanation: "Para los 24 meses la mayoría de los niños combinan dos palabras espontáneamente. La ausencia de esto es señal de alerta importante.",
            domain: .socialCommunication,
            ageRange: 18...30,
            riskAnswer: false,
            weight: 2,
            source: "CDC 2022; ASHA; DSM-5-TR"
        ),
        AgeScreeningQuestion(
            id: 3,
            text: "¿Tu hijo/a juega a hacer como si… (dar de comer a una muñeca, hablar por teléfono)?",
            explanation: "El juego simbólico o de ficción emerge alrededor de los 18-24 meses. Es un predictor importante del desarrollo cognitivo y social.",
            domain: .imaginativePlay,
            ageRange: 18...30,
            riskAnswer: false,
            weight: 2,
            source: "M-CHAT-R/F ítem 3; Leslie (1987); CDC 2022"
        ),
        AgeScreeningQuestion(
            id: 4,
            text: "¿Tu hijo/a señala cosas para compartirlas contigo (no solo para pedirlas)?",
            explanation: "Señalar para compartir interés ('mira ese perro') es diferente a señalar para pedir ('quiero eso'). El primero es el más relevante para el ASD.",
            domain: .jointAttention,
            ageRange: 18...30,
            riskAnswer: false,
            weight: 2,
            source: "M-CHAT-R/F ítem 7; Baron-Cohen (1989)"
        ),
        AgeScreeningQuestion(
            id: 5,
            text: "¿Tu hijo/a te muestra objetos llevándotelos para que los veas (no para que lo ayudes)?",
            explanation: "Mostrar objetos para compartir el interés (no solo para pedir ayuda) es una habilidad de atención conjunta clave.",
            domain: .jointAttention,
            ageRange: 18...30,
            riskAnswer: false,
            weight: 1,
            source: "M-CHAT-R/F ítem 9"
        ),
        AgeScreeningQuestion(
            id: 6,
            text: "¿Cuando tú giras a ver algo, tu hijo/a también gira para ver qué estás mirando?",
            explanation: "Seguir la mirada de un adulto es una habilidad de atención conjunta que emerge entre los 12 y 18 meses.",
            domain: .jointAttention,
            ageRange: 18...30,
            riskAnswer: false,
            weight: 1,
            source: "M-CHAT-R/F ítem 16"
        ),
        AgeScreeningQuestion(
            id: 7,
            text: "¿Tu hijo/a tiene contacto visual apropiado mientras interactúan?",
            explanation: "A los 18-24 meses el niño debe mirar consistentemente a los ojos durante juegos, conversaciones y rutinas diarias.",
            domain: .eyeContact,
            ageRange: 18...30,
            riskAnswer: false,
            weight: 2,
            source: "M-CHAT-R/F ítem 14; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 8,
            text: "¿Tu hijo/a imita lo que haces (por ejemplo: cocinar, limpiar, hablar por teléfono)?",
            explanation: "La imitación de acciones cotidianas es fundamental para el aprendizaje y el desarrollo social.",
            domain: .imitation,
            ageRange: 18...30,
            riskAnswer: false,
            weight: 1,
            source: "M-CHAT-R/F ítem 15"
        ),
        AgeScreeningQuestion(
            id: 9,
            text: "¿Tu hijo/a intenta que lo mires — te busca con la mirada para que lo elogies?",
            explanation: "Buscar aprobación y compartir logros con un adulto es un componente importante de la regulación social.",
            domain: .socialInteraction,
            ageRange: 18...30,
            riskAnswer: false,
            weight: 1,
            source: "M-CHAT-R/F ítem 17"
        ),
        AgeScreeningQuestion(
            id: 10,
            text: "¿Tu hijo/a muestra insistencia en rutinas específicas o se angustia mucho con cambios pequeños?",
            explanation: "La rigidez a los cambios y la insistencia en rutinas pueden indicar conductas restrictivas y repetitivas, características del ASD.",
            domain: .repetitiveBehavior,
            ageRange: 18...30,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B3; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 11,
            text: "¿Tu hijo/a ha perdido habilidades que antes tenía — dejó de decir palabras o de hacer cosas?",
            explanation: "La regresión del desarrollo — perder habilidades adquiridas — requiere evaluación especializada urgente. Ocurre en hasta 30% de los casos de ASD.",
            domain: .socialCommunication,
            ageRange: 18...30,
            riskAnswer: true,
            weight: 2,
            source: "DSM-5-TR; Luyster et al. (2005); Hoshino et al."
        ),
        AgeScreeningQuestion(
            id: 12,
            text: "¿Tu hijo/a muestra hipersensibilidad o hiposensibilidad inusual al dolor, temperatura o texturas?",
            explanation: "Las respuestas atípicas a estímulos sensoriales (no reaccionar al dolor, rechazar ciertas texturas) son frecuentes en el ASD.",
            domain: .sensoryBehavior,
            ageRange: 18...30,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B4; Marco et al. (2011)"
        )
    ]

    // 2 a 4 años — Perfil conductual + CARS-2 indicadores
    static let questions2to4: [AgeScreeningQuestion] = [
        AgeScreeningQuestion(
            id: 1,
            text: "¿Tu hijo/a tiene conversaciones simples de ida y vuelta contigo?",
            explanation: "A los 2-3 años los niños deben poder mantener intercambios conversacionales breves, aunque simples.",
            domain: .socialCommunication,
            ageRange: 24...48,
            riskAnswer: false,
            weight: 2,
            source: "CDC 2022; DSM-5-TR; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 2,
            text: "¿Tu hijo/a juega con otros niños — no solo al lado de ellos sino interactuando con ellos?",
            explanation: "El juego cooperativo (no solo paralelo) comienza a desarrollarse alrededor de los 2-3 años.",
            domain: .socialInteraction,
            ageRange: 24...48,
            riskAnswer: false,
            weight: 2,
            source: "CDC 2022; Parten (1932)"
        ),
        AgeScreeningQuestion(
            id: 3,
            text: "¿Tu hijo/a tiene juego de imaginación — juega a ser superhéroe, maestro, cocinero?",
            explanation: "El juego simbólico complejo emerge alrededor de los 3 años y es un indicador importante del desarrollo cognitivo y social.",
            domain: .imaginativePlay,
            ageRange: 24...48,
            riskAnswer: false,
            weight: 1,
            source: "CDC 2022; CDC 48 meses milestone"
        ),
        AgeScreeningQuestion(
            id: 4,
            text: "¿Tu hijo/a muestra empatía cuando otros están tristes o lastimados?",
            explanation: "La comprensión y respuesta a las emociones ajenas se desarrolla gradualmente entre los 2 y 4 años.",
            domain: .socialInteraction,
            ageRange: 24...48,
            riskAnswer: false,
            weight: 1,
            source: "CDC 2022; CDC 24 meses milestone; DSM-5-TR"
        ),
        AgeScreeningQuestion(
            id: 5,
            text: "¿Tu hijo/a tiene intereses muy específicos e intensos que dominan la mayoría del tiempo?",
            explanation: "Los intereses restringidos e intensos son una característica frecuente del ASD. Pueden ser beneficiosos pero también interfieren con el funcionamiento.",
            domain: .repetitiveBehavior,
            ageRange: 24...48,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B3; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 6,
            text: "¿Tu hijo/a se fascinó intensamente con partes de objetos (ruedas, engranajes, puertas)?",
            explanation: "El interés inusual en partes de objetos en lugar del objeto completo es una señal de alerta conductual para ASD.",
            domain: .repetitiveBehavior,
            ageRange: 24...48,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B3; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 7,
            text: "¿Tu hijo/a hace movimientos repetitivos como aletear, girar o balancearse cuando está emocionado o angustiado?",
            explanation: "Los movimientos repetitivos (stimming) son frecuentes en el ASD y sirven para la autorregulación sensorial.",
            domain: .repetitiveBehavior,
            ageRange: 24...48,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B1; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 8,
            text: "¿Tu hijo/a tiene dificultad para entender las emociones de otras personas?",
            explanation: "La comprensión de las emociones ajenas (teoría de la mente) puede estar afectada en el ASD.",
            domain: .socialInteraction,
            ageRange: 24...48,
            riskAnswer: true,
            weight: 1,
            source: "Baron-Cohen (1985); DSM-5-TR"
        ),
        AgeScreeningQuestion(
            id: 9,
            text: "¿Tu hijo/a usa gestos para comunicarse (señalar, mostrar, mover la cabeza)?",
            explanation: "El uso de gestos comunicativos complementa el lenguaje verbal y es importante para la comunicación social.",
            domain: .socialCommunication,
            ageRange: 24...48,
            riskAnswer: false,
            weight: 1,
            source: "DSM-5-TR Criterio A2; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 10,
            text: "¿Tu hijo/a busca olerse objetos, personas o comidas de forma inusual?",
            explanation: "La búsqueda sensorial olfativa o táctil inusual (oler objetos, lamer superficies) puede indicar procesamiento sensorial atípico.",
            domain: .sensoryBehavior,
            ageRange: 24...48,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B4; Marco et al. (2011)"
        )
    ]

    // 4 a 6 años — Habilidades sociales avanzadas + perfil sensorial
    static let questions4to6: [AgeScreeningQuestion] = [
        AgeScreeningQuestion(
            id: 1,
            text: "¿Tu hijo/a tiene amigos en la escuela o preescolar con quienes juega regularmente?",
            explanation: "Para los 4-5 años los niños típicamente forman amistades. La dificultad para hacer o mantener amigos es señal de alerta.",
            domain: .socialInteraction,
            ageRange: 48...72,
            riskAnswer: false,
            weight: 2,
            source: "CDC 2022; DSM-5-TR"
        ),
        AgeScreeningQuestion(
            id: 2,
            text: "¿Tu hijo/a entiende las reglas de juegos simples y puede seguirlas?",
            explanation: "Comprender y seguir reglas de juego requiere habilidades sociales, cognitivas y de lenguaje que se consolidan alrededor de los 4 años.",
            domain: .socialCommunication,
            ageRange: 48...72,
            riskAnswer: false,
            weight: 1,
            source: "CDC 2022 — 60 meses milestone"
        ),
        AgeScreeningQuestion(
            id: 3,
            text: "¿Tu hijo/a puede mantener conversaciones sobre temas que le interesan y también escuchar al otro?",
            explanation: "La conversación recíproca — no solo hablar sobre sus intereses sino escuchar y responder a los del otro — es una habilidad social avanzada.",
            domain: .socialCommunication,
            ageRange: 48...72,
            riskAnswer: false,
            weight: 2,
            source: "DSM-5-TR Criterio A1; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 4,
            text: "¿Tu hijo/a tiene dificultades marcadas para adaptarse a cambios en las rutinas escolares o del hogar?",
            explanation: "La resistencia intensa a los cambios (inflexibilidad) puede interferir con el funcionamiento diario y escolar.",
            domain: .repetitiveBehavior,
            ageRange: 48...72,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B3; CARS-2"
        ),
        AgeScreeningQuestion(
            id: 5,
            text: "¿Tu hijo/a tiene un vocabulario muy amplio sobre su tema favorito pero dificultad en conversaciones generales?",
            explanation: "El conocimiento muy especializado en un tema combinado con dificultades conversacionales generales es un patrón frecuente en el ASD de alto funcionamiento.",
            domain: .socialCommunication,
            ageRange: 48...72,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B3; Attwood (2007)"
        ),
        AgeScreeningQuestion(
            id: 6,
            text: "¿Tu hijo/a entiende el sarcasmo, los chistes o las expresiones figuradas ('tengo mariposas en el estómago')?",
            explanation: "La comprensión del lenguaje no literal es una habilidad pragmática que puede estar afectada en el ASD.",
            domain: .socialCommunication,
            ageRange: 48...72,
            riskAnswer: false,
            weight: 1,
            source: "DSM-5-TR Criterio A1; Happé (1994)"
        ),
        AgeScreeningQuestion(
            id: 7,
            text: "¿Tu hijo/a tiene hipersensibilidad marcada a texturas de ropa, sonidos, luces brillantes o ruidos?",
            explanation: "La hipersensibilidad sensorial puede causar malestar significativo e interferir con las actividades cotidianas.",
            domain: .sensoryBehavior,
            ageRange: 48...72,
            riskAnswer: true,
            weight: 1,
            source: "DSM-5-TR Criterio B4; Tomchek & Dunn (2007)"
        ),
        AgeScreeningQuestion(
            id: 8,
            text: "¿Los maestros o adultos que cuidan a tu hijo/a han expresado preocupaciones sobre sus habilidades sociales?",
            explanation: "La preocupación de educadores — que observan al niño en contextos de grupo — es un indicador clínicamente relevante.",
            domain: .socialInteraction,
            ageRange: 48...72,
            riskAnswer: true,
            weight: 2,
            source: "DSM-5-TR Criterio A; Criterio de funcionamiento"
        )
    ]

    static func questions(for ageInMonths: Int) -> [AgeScreeningQuestion] {
        switch ageInMonths {
        case 12..<18: return questions12to18
        case 18..<31: return questions18to30
        case 31..<49: return questions2to4
        case 49...72: return questions4to6
        default: return []
        }
    }
}

// MARK: - Resultado del screening por edad

struct AgeScreeningResult {
    let childId: UUID
    let ageInMonths: Int
    let answers: [Int: Bool]
    let questions: [AgeScreeningQuestion]
    let completedAt: Date

    init(childId: UUID, ageInMonths: Int, answers: [Int: Bool], questions: [AgeScreeningQuestion]) {
        self.childId = childId
        self.ageInMonths = ageInMonths
        self.answers = answers
        self.questions = questions
        self.completedAt = Date()
    }

    /// Score ponderado (cuenta los pesos de preguntas de alto riesgo)
    var weightedScore: Int {
        var score = 0
        for question in questions {
            if let answer = answers[question.id], answer == question.riskAnswer {
                score += question.weight
            }
        }
        return score
    }

    /// Preguntas con respuesta de riesgo
    var riskIndicators: [AgeScreeningQuestion] {
        questions.filter { q in answers[q.id] == q.riskAnswer }
    }

    /// Nivel de riesgo con semaforización
    var riskLevel: AgeScreeningRiskLevel {
        let score = weightedScore
        let totalWeight = questions.reduce(0) { $0 + $1.weight }
        let percentage = Double(score) / Double(max(totalWeight, 1))

        if percentage >= 0.4 { return .red }
        if percentage >= 0.2 { return .yellow }
        return .green
    }
}

enum AgeScreeningRiskLevel: String {
    case green  = "Desarrollo Típico"
    case yellow = "Algunos Indicadores"
    case red    = "Múltiples Indicadores"

    var color: Color {
        switch self {
        case .green:  return Color(red: 0.2, green: 0.7, blue: 0.4)
        case .yellow: return Color(red: 0.95, green: 0.7, blue: 0.2)
        case .red:    return Color(red: 0.85, green: 0.3, blue: 0.25)
        }
    }

    var icon: String {
        switch self {
        case .green:  return "checkmark.circle.fill"
        case .yellow: return "exclamationmark.triangle.fill"
        case .red:    return "exclamationmark.circle.fill"
        }
    }

    var emoji: String {
        switch self {
        case .green:  return "verde"
        case .yellow: return "amarillo"
        case .red:    return "rojo"
        }
    }

    var summaryTitle: String {
        switch self {
        case .green:
            return "El desarrollo de tu hijo/a sigue el curso esperado"
        case .yellow:
            return "Hay algunos indicadores que merecen atención"
        case .red:
            return "Varios indicadores presentes — consulta recomendada"
        }
    }

    var summaryDescription: String {
        switch self {
        case .green:
            return "Las respuestas no muestran señales de alerta significativas para el rango de edad. Continúa monitoreando el desarrollo y repite la evaluación en el próximo control pediátrico."
        case .yellow:
            return "Algunos indicadores observados merecen discusión con el pediatra. No significa un diagnóstico — muchos niños con estos indicadores tienen un desarrollo típico. Una consulta preventiva siempre es beneficiosa."
        case .red:
            return "Múltiples indicadores de alerta presentes. Te recomendamos buscar una evaluación profesional en los próximos 30 días. El diagnóstico temprano y la intervención son los factores más importantes para el pronóstico."
        }
    }

    var nextSteps: [String] {
        switch self {
        case .green:
            return [
                "Continúa con los controles pediátricos regulares",
                "Sigue observando el desarrollo con el diario de comportamiento",
                "Repite esta evaluación en 3-6 meses o si tienes nuevas preocupaciones"
            ]
        case .yellow:
            return [
                "Menciona estos indicadores en el próximo control pediátrico",
                "Exporta el reporte de esta app para llevar a la consulta",
                "Considera pedir una derivación a un especialista en desarrollo infantil",
                "Continúa registrando comportamientos en el diario"
            ]
        case .red:
            return [
                "Contacta a tu pediatra esta semana para una consulta",
                "Solicita una derivación a neuropediatra, psicólogo infantil o especialista en ASD",
                "Exporta el reporte completo para la consulta médica",
                "Busca servicios de intervención temprana en tu comunidad"
            ]
        }
    }

    var pediatricScript: String {
        switch self {
        case .green:
            return "\"Quería comentarle que usé una app de screening del desarrollo y los resultados fueron tranquilizadores. ¿Podría revisarlo brevemente en esta consulta?\""
        case .yellow:
            return "\"Usé el cuestionario de evaluación del desarrollo y obtuve algunos indicadores. Tengo el reporte completo. ¿Podría derivarme a un especialista en desarrollo infantil para una evaluación más completa?\""
        case .red:
            return "\"Tengo preocupaciones sobre el desarrollo de mi hijo/a. Usé el cuestionario M-CHAT-R/F y los resultados muestran varios indicadores de alerta. Necesito una derivación urgente a un especialista en neurodesarrollo o ASD.\""
        }
    }
}

// MARK: - Vista del flujo de screening por edad

struct AgeBasedScreeningView: View {

    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var currentIndex = 0
    @State private var answers: [Int: Bool] = [:]
    @State private var isCompleted = false
    @State private var result: AgeScreeningResult?
    @State private var direction = 1
    @State private var showExitAlert = false

    var child: ChildProfile? { appState.activeChildProfile }

    private var questions: [AgeScreeningQuestion] {
        guard let child else { return [] }
        return AgeScreeningQuestion.questions(for: child.ageInMonths)
    }

    private var currentQuestion: AgeScreeningQuestion? {
        guard currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()

                if isCompleted, let result {
                    AgeScreeningResultView(result: result)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.95)),
                            removal: .opacity
                        ))
                } else if let question = currentQuestion {
                    questionFlow(question: question)
                } else {
                    noQuestionsView
                }
            }
            .navigationTitle(ageGroupTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { showExitAlert = true }
                        .foregroundStyle(.secondary)
                }
                if currentIndex > 0 && !isCompleted {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                direction = -1
                                if currentIndex > 0 { currentIndex -= 1 }
                            }
                        } label: {
                            Image(systemName: "arrow.left.circle")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .alert("¿Salir de la evaluación?", isPresented: $showExitAlert) {
                Button("Continuar evaluación", role: .cancel) {}
                Button("Salir", role: .destructive) { dismiss() }
            } message: {
                Text("Tu progreso se perderá.")
            }
        }
    }

    private var ageGroupTitle: String {
        guard let child else { return "Evaluación por Edad" }
        let months = child.ageInMonths
        switch months {
        case 12..<18: return "Evaluación 12-18 meses"
        case 18..<31: return "Evaluación 18-30 meses"
        case 31..<49: return "Evaluación 2-4 años"
        default:      return "Evaluación 4-6 años"
        }
    }

    // MARK: - Flujo de preguntas

    private func questionFlow(question: AgeScreeningQuestion) -> some View {
        VStack(spacing: 0) {
            // Progress header
            ageProgressHeader

            // Pregunta
            VStack(alignment: .leading, spacing: 20) {
                Spacer()

                // Domain badge
                Label(question.domain.rawValue, systemImage: question.domain.icon)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(Color(question.domain.color))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color(question.domain.color).opacity(0.12), in: Capsule())

                // Texto de la pregunta
                Text(question.text)
                    .font(.system(.title3, design: .rounded, weight: .medium))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)

                // Explicación contextual
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .font(.caption)
                        .foregroundStyle(Color.emPrimary.opacity(0.7))
                        .padding(.top, 2)
                    Text(question.explanation)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .lineSpacing(2)
                }
                .padding(12)
                .background(Color.emPrimary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                // Fuente científica
                Text("Fuente: \(question.source)")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.tertiary)

                Spacer()
            }
            .padding(.horizontal, 24)
            .id(currentIndex)
            .transition(.asymmetric(
                insertion: .move(edge: direction > 0 ? .trailing : .leading).combined(with: .opacity),
                removal: .move(edge: direction > 0 ? .leading : .trailing).combined(with: .opacity)
            ))

            // Botones de respuesta
            ageAnswerButtons(question: question)
        }
    }

    private var ageProgressHeader: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.gray.opacity(0.15)).frame(height: 6)
                    Capsule()
                        .fill(Color.emPrimary)
                        .frame(width: geo.size.width * Double(currentIndex) / Double(max(questions.count, 1)), height: 6)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentIndex)
                }
            }
            .frame(height: 6)
            .padding(.horizontal, 20)

            HStack {
                Text("\(currentIndex + 1) de \(questions.count)")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentIndex)
                Spacer()
                if let child {
                    Text(child.ageDisplayText)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 4)

            Divider()
        }
        .padding(.top, 8)
    }

    private func ageAnswerButtons(question: AgeScreeningQuestion) -> some View {
        let childId = appState.activeChildProfile?.id ?? UUID()

        return VStack(spacing: 12) {
            // Botón SÍ
            ageAnswerButton(
                label: "Sí",
                icon: "checkmark.circle.fill",
                color: Color(red: 0.22, green: 0.72, blue: 0.55),
                value: true,
                question: question,
                childId: childId
            )
            // Botón NO
            ageAnswerButton(
                label: "No",
                icon: "xmark.circle.fill",
                color: Color(red: 0.75, green: 0.30, blue: 0.35),
                value: false,
                question: question,
                childId: childId
            )
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 40)
    }

    private func ageAnswerButton(
        label: String,
        icon: String,
        color: Color,
        value: Bool,
        question: AgeScreeningQuestion,
        childId: UUID
    ) -> some View {
        let isSelected = answers[question.id] == value
        let isRisk = value == question.riskAnswer

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                direction = 1
                answers[question.id] = value
                if currentIndex < questions.count - 1 {
                    currentIndex += 1
                } else {
                    complete(childId: childId)
                }
            }
            if isRisk {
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
                Text(label)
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
                    .shadow(color: isSelected ? color.opacity(0.4) : .clear, radius: 8, y: 3)
            )
        }
        .buttonStyle(.plain)
    }

    private func complete(childId: UUID) {
        guard let child else { return }
        result = AgeScreeningResult(
            childId: childId,
            ageInMonths: child.ageInMonths,
            answers: answers,
            questions: questions
        )
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isCompleted = true
        }
    }

    private var noQuestionsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.badge.clock.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.emPrimary.opacity(0.7))

            Text("Evaluación no disponible para esta edad")
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .multilineTextAlignment(.center)

            Text("Las evaluaciones están disponibles para niños de 12 a 72 meses (1 a 6 años).")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Vista de resultado del screening por edad

struct AgeScreeningResultView: View {

    let result: AgeScreeningResult
    @Environment(\.dismiss) private var dismiss
    @State private var mochiMood: MochiMood = .thinking
    @State private var animateIn = false
    @State private var showRiskItems = false
    @State private var showScript = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // Mochi + título
                VStack(spacing: 12) {
                    MochiMascot(mood: mochiMood, size: 100)
                    Text(result.riskLevel.summaryTitle)
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .padding(.top, 24)
                .opacity(animateIn ? 1 : 0)
                .offset(y: animateIn ? 0 : 20)

                // Semaforización visual
                semaphoreCard
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 25)

                // Indicadores detectados
                if !result.riskIndicators.isEmpty {
                    riskIndicatorsSection
                        .opacity(animateIn ? 1 : 0)
                        .offset(y: animateIn ? 0 : 30)
                }

                // Próximos pasos
                nextStepsSection
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 35)

                // Guión para el pediatra
                pediatricScriptSection
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 40)

                // Disclaimer
                disclaimerFooter
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 45)

                // Botón cerrar
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    dismiss()
                } label: {
                    Text("Cerrar evaluación")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(Color.emPrimary))
                }
                .padding(.bottom, 30)
                .opacity(animateIn ? 1 : 0)
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    animateIn = true
                    mochiMood = result.riskLevel == .green ? .happy :
                                result.riskLevel == .yellow ? .worried : .worried
                }
                switch result.riskLevel {
                case .green:  UINotificationFeedbackGenerator().notificationOccurred(.success)
                case .yellow: UINotificationFeedbackGenerator().notificationOccurred(.warning)
                case .red:    UINotificationFeedbackGenerator().notificationOccurred(.error)
                }
            }
        }
    }

    // MARK: - Semáforo visual

    private var semaphoreCard: some View {
        VStack(spacing: 16) {
            HStack {
                // Semáforo
                VStack(spacing: 8) {
                    ForEach([AgeScreeningRiskLevel.red, .yellow, .green], id: \.rawValue) { level in
                        Circle()
                            .fill(level == result.riskLevel ? level.color : level.color.opacity(0.2))
                            .frame(width: level == result.riskLevel ? 36 : 24, height: level == result.riskLevel ? 36 : 24)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: animateIn)
                    }
                }
                .padding(8)
                .background(Color.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: result.riskLevel.icon)
                            .font(.title2)
                            .foregroundStyle(result.riskLevel.color)
                            .symbolEffect(.bounce.up, value: animateIn)
                        Text(result.riskLevel.rawValue)
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(result.riskLevel.color)
                    }

                    Text("\(result.riskIndicators.count) de \(result.questions.count) indicadores presentes")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Divider()

            Text(result.riskLevel.summaryDescription)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.secondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .earlyMindCard()
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(result.riskLevel.color.opacity(0.3), lineWidth: 2)
        )
    }

    // MARK: - Indicadores de riesgo

    private var riskIndicatorsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showRiskItems.toggle()
                }
            } label: {
                HStack {
                    Label("Ver indicadores detectados (\(result.riskIndicators.count))", systemImage: "exclamationmark.triangle.fill")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(result.riskLevel.color)
                    Spacer()
                    Image(systemName: showRiskItems ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            if showRiskItems {
                ForEach(result.riskIndicators, id: \.id) { question in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: question.domain.icon)
                            .font(.caption)
                            .foregroundStyle(Color(question.domain.color))
                            .frame(width: 16)
                            .padding(.top, 2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(question.domain.rawValue)
                                .font(.system(.caption2, design: .rounded, weight: .semibold))
                                .foregroundStyle(Color(question.domain.color))
                            Text(question.text)
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
        .earlyMindCard()
    }

    // MARK: - Próximos pasos

    private var nextStepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Próximos pasos recomendados", systemImage: "arrow.right.circle.fill")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Color.emPrimary)

            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(result.riskLevel.nextSteps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.emPrimary.opacity(0.12))
                                .frame(width: 28, height: 28)
                            Text("\(index + 1)")
                                .font(.system(.caption, design: .rounded, weight: .bold))
                                .foregroundStyle(Color.emPrimary)
                        }
                        Text(step)
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .earlyMindCard()
    }

    // MARK: - Guión para el pediatra

    private var pediatricScriptSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showScript.toggle()
                }
            } label: {
                HStack {
                    Label("Cómo hablar con tu pediatra", systemImage: "stethoscope")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(Color.emSecondary)
                    Spacer()
                    Image(systemName: showScript ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            if showScript {
                Text("Puedes decirle esto a tu médico:")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)

                Text(result.riskLevel.pediatricScript)
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundStyle(.primary)
                    .padding(12)
                    .background(Color.emSecondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .earlyMindCard()
    }

    // MARK: - Disclaimer footer

    private var disclaimerFooter: some View {
        Text("Esta evaluación es orientativa y no constituye un diagnóstico médico. Solo un profesional de la salud especializado puede diagnosticar el Trastorno del Espectro Autista.")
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
}

// MARK: - Preview

#Preview("Age Screening") {
    AgeBasedScreeningView()
        .environment(AppState())
}
