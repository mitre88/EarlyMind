// NotificationService.swift
// Servicio de notificaciones locales para EarlyMind.
// Recordatorios 7AM y 7PM — motivacionales para padres.
// Requiere: UserNotifications framework

import SwiftUI
import UserNotifications
import Observation

@Observable
@MainActor
final class NotificationService {

    // MARK: - Estado

    var isAuthorized: Bool = false
    var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "em_notificationsEnabled") }
        set {
            UserDefaults.standard.set(newValue, forKey: "em_notificationsEnabled")
            if newValue {
                Task { await scheduleDefaultReminders() }
            } else {
                cancelAllReminders()
            }
        }
    }

    // MARK: - Solicitar permisos

    func requestPermissions() async {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(
                options: [.alert, .badge, .sound]
            )
            isAuthorized = granted
        } catch {
            isAuthorized = false
        }
    }

    // MARK: - Programar recordatorios 7AM y 7PM

    func scheduleDefaultReminders() async {
        guard isEnabled && isAuthorized else { return }

        let center = UNUserNotificationCenter.current()

        // Cancelar previos para evitar duplicados
        center.removePendingNotificationRequests(withIdentifiers: [
            "em_morning_reminder",
            "em_evening_reminder"
        ])

        // Mensajes motivacionales para padres
        let morningMessages = [
            ("Buenos días, cuidador/a 💙", "Un nuevo día para observar y aprender junto a tu hijo/a. ¿Has notado algo especial hoy?"),
            ("¡Empieza el día con atención!", "Registra los comportamientos de tu hijo/a en el diario. Cada observación cuenta."),
            ("Mochi te saluda 🧠", "El desarrollo de tu hijo/a es único. Tómate un momento para observarlo hoy.")
        ]

        let eveningMessages = [
            ("Revisión del día 🌙", "¿Cómo estuvo el día de tu pequeño/a? Anota tus observaciones antes de que se te olviden."),
            ("Momento para el diario", "Antes de dormir, registra los comportamientos que observaste hoy. Tu seguimiento hace la diferencia."),
            ("Mochi quiere saber 🧠", "¿Hubo algún momento especial hoy? El diario de comportamiento está listo.")
        ]

        let morningRandom = morningMessages[Int.random(in: 0..<morningMessages.count)]
        let eveningRandom = eveningMessages[Int.random(in: 0..<eveningMessages.count)]

        // Notificación 7AM
        await scheduleCalendarNotification(
            id: "em_morning_reminder",
            title: morningRandom.0,
            body: morningRandom.1,
            hour: 7,
            minute: 0,
            sound: .default
        )

        // Notificación 7PM
        await scheduleCalendarNotification(
            id: "em_evening_reminder",
            title: eveningRandom.0,
            body: eveningRandom.1,
            hour: 19,
            minute: 0,
            sound: .default
        )
    }

    // MARK: - Notificación de resultado M-CHAT-R/F

    func scheduleScreeningFollowUp(riskLevel: MCHATRiskLevel, childName: String) async {
        guard isAuthorized else { return }

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["em_mchat_followup"])

        let content = UNMutableNotificationContent()
        content.badge = 1
        content.sound = .default

        switch riskLevel {
        case .low:
            content.title = "Seguimiento de \(childName)"
            content.body = "Han pasado 30 días desde el último screening M-CHAT-R/F. Considera realizarlo nuevamente."
        case .medium:
            content.title = "Recordatorio importante"
            content.body = "Recuerda consultar con el pediatra sobre los resultados de \(childName). Una evaluación temprana ayuda."
        case .high:
            content.title = "Acción recomendada"
            content.body = "¿Ya contactaste a un especialista para \(childName)? Estamos aquí para apoyarte."
        }

        // Trigger: 30 días después
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 30 * 24 * 60 * 60, repeats: false)
        let request = UNNotificationRequest(identifier: "em_mchat_followup", content: content, trigger: trigger)
        try? await center.add(request)
    }

    // MARK: - Cancelar

    func cancelAllReminders() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [
            "em_morning_reminder",
            "em_evening_reminder",
            "em_mchat_followup"
        ])
    }

    // MARK: - Helpers privados

    private func scheduleCalendarNotification(
        id: String,
        title: String,
        body: String,
        hour: Int,
        minute: Int,
        sound: UNNotificationSound
    ) async {
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = sound

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        try? await center.add(request)
    }
}
