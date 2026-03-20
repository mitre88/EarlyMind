// EarlyMindApp.swift
// Punto de entrada principal de EarlyMind.
// iOS 26+ — SwiftUI — @main — @Observable pattern

import SwiftUI
import UserNotifications

@main
struct EarlyMindApp: App {

    // Estado global de la app usando @Observable (iOS 17+)
    @State private var appState = AppState()
    @State private var notificationService = NotificationService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(notificationService)
                .onAppear {
                    // Solicitar permisos de notificaciones al primer launch
                    Task {
                        await notificationService.requestPermissions()
                        await notificationService.scheduleDefaultReminders()
                    }
                }
        }
    }
}
