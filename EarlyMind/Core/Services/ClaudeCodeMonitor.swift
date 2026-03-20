// ClaudeCodeMonitor.swift
// Monitor de procesos Claude Code en el Mac.
// Escucha un servidor HTTP local en localhost:7891 donde un helper
// de macOS reporta si Claude Code está activo.
// Usa Network framework para comunicación eficiente.
//
// Flujo:
// 1. La app inicia un polling HTTP a localhost:7891/status cada 5 segundos
// 2. Un script helper en el Mac puede escribir al endpoint
// 3. La app actualiza Live Activity según el estado
//
// Helper script de ejemplo (bash):
// while true; do
//   pids=$(pgrep -f "claude" 2>/dev/null)
//   if [ -n "$pids" ]; then
//     curl -s -X POST http://localhost:7891/active 2>/dev/null
//   else
//     curl -s -X POST http://localhost:7891/idle 2>/dev/null
//   fi
//   sleep 5
// done

import Foundation
import Network
import Observation
import ActivityKit
import UIKit

@Observable
@MainActor
final class ClaudeCodeMonitor {

    // MARK: - Estado observado

    var isClaudeActive: Bool = false
    var lastCheckDate: Date?
    var connectionError: String?
    var isMonitoring: Bool = false

    // MARK: - Privado

    private let serverURL = URL(string: "http://localhost:7891/status")!
    private var monitorTask: Task<Void, Never>?
    private let pollInterval: TimeInterval = 5.0

    // MARK: - Iniciar monitoreo

    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true
        connectionError = nil

        monitorTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.checkClaudeStatus()
                try? await Task.sleep(for: .seconds(self?.pollInterval ?? 5))
            }
        }
    }

    func stopMonitoring() {
        monitorTask?.cancel()
        monitorTask = nil
        isMonitoring = false
    }

    // MARK: - Consultar estado via HTTP

    private func checkClaudeStatus() async {
        do {
            let (data, response) = try await URLSession.shared.data(from: serverURL)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                // Servidor no responde — asumir idle
                await updateStatus(active: false, error: nil)
                return
            }

            // Parse respuesta JSON: {"active": true/false, "tokens": 1234}
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let active = json["active"] as? Bool {
                await updateStatus(active: active, error: nil)
            }

        } catch {
            // Sin servidor — Claude Code no está activo
            await updateStatus(active: false, error: nil)
        }

        lastCheckDate = Date()
    }

    @MainActor
    private func updateStatus(active: Bool, error: String?) {
        let wasActive = isClaudeActive
        isClaudeActive = active
        connectionError = error

        // Solo actualizar Live Activity si cambió el estado
        if wasActive != active {
            Task {
                await ClaudeTrackerLiveActivity.shared.update(isActive: active)
            }
        }

        // Haptic feedback cuando detecta actividad
        if active && !wasActive {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
    }

    // MARK: - Servidor simple integrado (recibe actualizaciones del Mac)
    // El servidor usa NWListener para escuchar en el puerto 7891

    private var listener: NWListener?

    func startLocalServer() {
        do {
            let params = NWParameters.tcp
            params.allowLocalEndpointReuse = true
            listener = try NWListener(using: params, on: 7891)

            listener?.newConnectionHandler = { [weak self] connection in
                connection.start(queue: .main)
                Task { @MainActor [weak self] in
                    await self?.handleIncomingConnection(connection)
                }
            }

            listener?.start(queue: .main)
        } catch {
            connectionError = "No se pudo iniciar el servidor local: \(error.localizedDescription)"
        }
    }

    private func handleIncomingConnection(_ connection: NWConnection) async {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 512) { [weak self] data, _, _, _ in
            guard let self, let data, let text = String(data: data, encoding: .utf8) else { return }

            Task { @MainActor in
                if text.contains("POST /active") {
                    await self.updateStatus(active: true, error: nil)
                } else if text.contains("POST /idle") {
                    await self.updateStatus(active: false, error: nil)
                }

                // Responder HTTP 200
                let response = "HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK"
                connection.send(
                    content: response.data(using: .utf8),
                    completion: .contentProcessed { _ in connection.cancel() }
                )
            }
        }
    }
}

// MARK: - Live Activity para Claude Code (Dynamic Island)

/// Atributos de la Live Activity del tracker de Claude Code.
/// NOTA: Esta definición es compartida con la extensión EarlyMindLiveActivity.
/// Debe mantenerse sincronizada con EarlyMindLiveActivityWidget.swift.
struct ClaudeTrackerAttributes: ActivityAttributes {

    struct ContentState: Codable, Hashable {
        var isActive: Bool
        var lastUpdate: Date
        var statusText: String {
            isActive ? "Claude está trabajando..." : "Claude en reposo"
        }
    }

    let sessionStartDate: Date
}

// MARK: - Servicio de Live Activity

final class ClaudeTrackerLiveActivity {

    static let shared = ClaudeTrackerLiveActivity()
    private init() {}

    private var currentActivity: Activity<ClaudeTrackerAttributes>?

    func start() async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        // Terminar actividad previa si existe
        await endAll()

        let attributes = ClaudeTrackerAttributes(sessionStartDate: Date())
        let state = ClaudeTrackerAttributes.ContentState(isActive: false, lastUpdate: Date())

        do {
            currentActivity = try Activity<ClaudeTrackerAttributes>.request(
                attributes: attributes,
                content: .init(state: state, staleDate: Date().addingTimeInterval(300)),
                pushType: nil
            )
        } catch {
            print("[EarlyMind] Error iniciando Live Activity: \(error)")
        }
    }

    func update(isActive: Bool) async {
        let state = ClaudeTrackerAttributes.ContentState(isActive: isActive, lastUpdate: Date())
        await currentActivity?.update(.init(state: state, staleDate: Date().addingTimeInterval(60)))
    }

    func end() async {
        let state = ClaudeTrackerAttributes.ContentState(isActive: false, lastUpdate: Date())
        await currentActivity?.end(
            .init(state: state, staleDate: nil),
            dismissalPolicy: .immediate
        )
        currentActivity = nil
    }

    private func endAll() async {
        for activity in Activity<ClaudeTrackerAttributes>.activities {
            await activity.end(dismissalPolicy: .immediate)
        }
    }
}
