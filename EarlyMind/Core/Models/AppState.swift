// AppState.swift
// Estado global de la aplicación.
// Usa @Observable para reactividad moderna (iOS 17+).

import SwiftUI
import Observation

@Observable
@MainActor
final class AppState {

    // MARK: - Onboarding

    /// Si el usuario ya completó el onboarding (persiste en UserDefaults)
    /// NOTA: debe ser stored property (no computed) para que @Observable trackee cambios
    var hasCompletedOnboarding: Bool = UserDefaults.standard.bool(forKey: "em_hasCompletedOnboarding") {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: "em_hasCompletedOnboarding") }
    }

    // MARK: - Perfiles de hijos

    /// Lista de perfiles de hijos registrados
    var childProfiles: [ChildProfile] = []

    /// Perfil activo seleccionado
    var activeChildProfile: ChildProfile? {
        didSet {
            if let profile = activeChildProfile {
                UserDefaults.standard.set(profile.id.uuidString, forKey: "em_activeChildId")
            }
        }
    }

    // MARK: - Configuración de idioma

    /// Idioma seleccionado por el usuario (override del sistema)
    var selectedLanguage: AppLanguage = {
        let stored = UserDefaults.standard.string(forKey: "em_selectedLanguage") ?? "es"
        return AppLanguage(rawValue: stored) ?? .spanish
    }() {
        didSet { UserDefaults.standard.set(selectedLanguage.rawValue, forKey: "em_selectedLanguage") }
    }

    // MARK: - Notificaciones

    /// Si las notificaciones diarias están activas
    var notificationsEnabled: Bool = UserDefaults.standard.bool(forKey: "em_notificationsEnabled") {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: "em_notificationsEnabled") }
    }

    // MARK: - Claude Tracker

    /// Si hay proceso de Claude Code activo detectado
    var isClaudeCodeActive: Bool = false

    /// Última actividad detectada de Claude Code
    var lastClaudeActivity: Date?

    // MARK: - Init

    init() {
        // Cargar perfiles guardados desde UserDefaults/CoreData
        self.childProfiles = Self.loadProfiles()

        // Restaurar perfil activo
        if let savedId = UserDefaults.standard.string(forKey: "em_activeChildId"),
           let uuid = UUID(uuidString: savedId) {
            self.activeChildProfile = childProfiles.first { $0.id == uuid }
        } else {
            self.activeChildProfile = childProfiles.first
        }

        // Activar notificaciones por defecto
        if !UserDefaults.standard.bool(forKey: "em_notificationsEnabledSet") {
            UserDefaults.standard.set(true, forKey: "em_notificationsEnabled")
            UserDefaults.standard.set(true, forKey: "em_notificationsEnabledSet")
        }
    }

    // MARK: - Helpers

    func addChildProfile(_ profile: ChildProfile) {
        childProfiles.append(profile)
        activeChildProfile = profile
        Self.saveProfiles(childProfiles)
    }

    func removeChildProfile(_ profile: ChildProfile) {
        childProfiles.removeAll { $0.id == profile.id }
        if activeChildProfile?.id == profile.id {
            activeChildProfile = childProfiles.first
        }
        Self.saveProfiles(childProfiles)
    }

    // MARK: - Persistencia simple con UserDefaults (en app real usar CoreData)

    private static func loadProfiles() -> [ChildProfile] {
        guard let data = UserDefaults.standard.data(forKey: "em_childProfiles"),
              let profiles = try? JSONDecoder().decode([ChildProfile].self, from: data) else {
            return []
        }
        return profiles
    }

    static func saveProfiles(_ profiles: [ChildProfile]) {
        if let data = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(data, forKey: "em_childProfiles")
        }
    }
}

// MARK: - Idiomas soportados

enum AppLanguage: String, CaseIterable {
    case spanish = "es"
    case english = "en"
    case french  = "fr"

    var displayName: String {
        switch self {
        case .spanish: return "Español"
        case .english: return "English"
        case .french:  return "Français"
        }
    }

    var flag: String {
        switch self {
        case .spanish: return "🇪🇸"
        case .english: return "🇬🇧"
        case .french:  return "🇫🇷"
        }
    }
}
