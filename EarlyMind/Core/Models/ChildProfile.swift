// ChildProfile.swift
// Modelo de perfil de un niño monitoreado.
// Codable para persistencia, Identifiable para SwiftUI.

import SwiftUI
import Foundation

struct ChildProfile: Identifiable, Codable, Hashable {

    let id: UUID
    var name: String
    var birthDate: Date
    var photoData: Data?    // Foto opcional guardada como Data

    // MARK: - Computed properties

    /// Edad en meses calculada desde la fecha de nacimiento
    var ageInMonths: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.month], from: birthDate, to: Date())
        return max(0, components.month ?? 0)
    }

    /// Edad en años y meses para mostrar
    var ageDisplayText: String {
        let months = ageInMonths
        let years = months / 12
        let remainingMonths = months % 12

        if years == 0 {
            return "\(months) meses"
        } else if remainingMonths == 0 {
            return "\(years) año\(years > 1 ? "s" : "")"
        } else {
            return "\(years) año\(years > 1 ? "s" : ""), \(remainingMonths) mes\(remainingMonths > 1 ? "es" : "")"
        }
    }

    /// Grupo de edad para mostrar las señales de alerta correctas
    var ageGroup: AgeGroup {
        let months = ageInMonths
        switch months {
        case 0..<6:   return .zeroToSix
        case 6..<12:  return .sixToTwelve
        case 12..<18: return .twelveToEighteen
        case 18..<31: return .eighteenToThirty
        case 31..<49: return .thirtyToFortyEight
        case 49..<61: return .fortyEightToSixty
        default:      return .sixtyToSeventyTwo
        }
    }

    /// Si el niño es elegible para la evaluacion adaptativa por edad (12 a 72 meses = 1 a 6 anios)
    var isEligibleForAgeScreening: Bool {
        let months = ageInMonths
        return months >= 12 && months <= 72
    }

    /// Si el niño está en el rango de edad para M-CHAT-R/F (16-30 meses)
    var isEligibleForMCHAT: Bool {
        let months = ageInMonths
        return months >= 16 && months <= 30
    }

    // MARK: - Init

    init(id: UUID = UUID(), name: String, birthDate: Date, photoData: Data? = nil) {
        self.id = id
        self.name = name
        self.birthDate = birthDate
        self.photoData = photoData
    }

    // MARK: - Imagen de perfil

    var profileImage: Image {
        if let data = photoData, let uiImage = UIImage(data: data) {
            return Image(uiImage: uiImage)
        }
        return Image(systemName: "person.circle.fill")
    }
}

// MARK: - Grupos de edad para señales de alerta

enum AgeGroup: String, CaseIterable, Codable {
    case zeroToSix          = "0-6 meses"
    case sixToTwelve        = "6-12 meses"
    case twelveToEighteen   = "12-18 meses"
    case eighteenToThirty   = "18-30 meses"
    case thirtyToFortyEight = "30 meses-4 anios"
    case fortyEightToSixty  = "4-5 anios"
    case sixtyToSeventyTwo  = "5-6 anios"

    var displayName: String { rawValue }

    var icon: String {
        switch self {
        case .zeroToSix:            return "figure.and.child.holdinghands"
        case .sixToTwelve:          return "figure.child"
        case .twelveToEighteen:     return "figure.child.circle"
        case .eighteenToThirty:     return "figure.walk"
        case .thirtyToFortyEight:   return "figure.run"
        case .fortyEightToSixty:    return "figure.run.circle"
        case .sixtyToSeventyTwo:    return "figure.stand"
        }
    }

    var monthRange: ClosedRange<Int> {
        switch self {
        case .zeroToSix:            return 0...5
        case .sixToTwelve:          return 6...11
        case .twelveToEighteen:     return 12...17
        case .eighteenToThirty:     return 18...30
        case .thirtyToFortyEight:   return 31...48
        case .fortyEightToSixty:    return 49...60
        case .sixtyToSeventyTwo:    return 61...72
        }
    }

    /// Nombre descriptivo del screening disponible para este grupo
    var screeningName: String {
        switch self {
        case .zeroToSix:            return "Seguimiento con pediatra"
        case .sixToTwelve:          return "Seniales de alerta 6-12 meses"
        case .twelveToEighteen:     return "Evaluacion 12-18 meses"
        case .eighteenToThirty:     return "M-CHAT-R/F + Evaluacion 18-30 meses"
        case .thirtyToFortyEight:   return "Evaluacion conductual 2-4 anios"
        case .fortyEightToSixty:    return "Perfil sensorial y social 4-5 anios"
        case .sixtyToSeventyTwo:    return "Perfil sensorial y social 5-6 anios"
        }
    }
}
