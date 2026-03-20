// ScreeningStore.swift
// Almacén de datos para screenings M-CHAT-R/F, entradas del diario
// y observaciones de hitos. Persiste en UserDefaults con JSON.
// (En producción migrar a Core Data o SwiftData.)

import SwiftUI
import Observation

@Observable
@MainActor
final class ScreeningStore {

    // MARK: - Datos persistidos

    var screenings: [MCHATResult] = []
    var behaviorLogs: [BehaviorLogEntry] = []
    var milestoneObservations: [MilestoneObservation] = []

    // MARK: - Init — cargar datos al iniciar

    init() {
        loadAll()
    }

    // MARK: - Screenings M-CHAT-R/F

    func saveScreening(_ result: MCHATResult) {
        screenings.append(result)
        saveScreenings()
    }

    func screenings(for childId: UUID) -> [MCHATResult] {
        screenings
            .filter { $0.childId == childId }
            .sorted { $0.completedAt > $1.completedAt }
    }

    func latestScreening(for childId: UUID) -> MCHATResult? {
        screenings(for: childId).first
    }

    // MARK: - Diario de comportamiento

    func addBehaviorLog(_ entry: BehaviorLogEntry) {
        behaviorLogs.insert(entry, at: 0)
        saveBehaviorLogs()
    }

    func behaviorLogs(for childId: UUID, limit: Int? = nil) -> [BehaviorLogEntry] {
        let filtered = behaviorLogs
            .filter { $0.childId == childId }
            .sorted { $0.date > $1.date }
        if let limit {
            return Array(filtered.prefix(limit))
        }
        return filtered
    }

    func behaviorLogs(for childId: UUID, on date: Date) -> [BehaviorLogEntry] {
        let calendar = Calendar.current
        return behaviorLogs
            .filter { $0.childId == childId }
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.date > $1.date }
    }

    func deleteBehaviorLog(_ entry: BehaviorLogEntry) {
        behaviorLogs.removeAll { $0.id == entry.id }
        saveBehaviorLogs()
    }

    // MARK: - Observaciones de hitos

    func recordMilestone(_ observation: MilestoneObservation) {
        // Reemplazar si ya existe observación del mismo hito para ese niño
        milestoneObservations.removeAll {
            $0.childId == observation.childId && $0.milestoneId == observation.milestoneId
        }
        milestoneObservations.append(observation)
        saveMilestoneObservations()
    }

    func milestoneObservation(childId: UUID, milestoneId: UUID) -> MilestoneObservation? {
        milestoneObservations.first {
            $0.childId == childId && $0.milestoneId == milestoneId
        }
    }

    // MARK: - Estadísticas

    /// Porcentaje de hitos logrados en el rango de edad del niño
    func milestoneProgress(for child: ChildProfile) -> Double {
        let relevantMilestones = DevelopmentMilestone.redFlagMilestones.filter {
            $0.ageGroupMonths.contains(child.ageInMonths)
        }
        guard !relevantMilestones.isEmpty else { return 0 }

        let achieved = relevantMilestones.filter { milestone in
            milestoneObservation(childId: child.id, milestoneId: milestone.id)?.achieved == true
        }.count

        return Double(achieved) / Double(relevantMilestones.count)
    }

    /// Total de entradas en el diario este mes
    func behaviorLogCountThisMonth(for childId: UUID) -> Int {
        let calendar = Calendar.current
        let now = Date()
        return behaviorLogs.filter {
            $0.childId == childId &&
            calendar.isDate($0.date, equalTo: now, toGranularity: .month)
        }.count
    }

    // MARK: - Persistencia

    private func loadAll() {
        screenings = loadData([MCHATResult].self, key: "em_screenings") ?? []
        behaviorLogs = loadData([BehaviorLogEntry].self, key: "em_behaviorLogs") ?? []
        milestoneObservations = loadData([MilestoneObservation].self, key: "em_milestoneObs") ?? []
    }

    private func saveScreenings() {
        saveData(screenings, key: "em_screenings")
    }

    private func saveBehaviorLogs() {
        saveData(behaviorLogs, key: "em_behaviorLogs")
    }

    private func saveMilestoneObservations() {
        saveData(milestoneObservations, key: "em_milestoneObs")
    }

    private func loadData<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private func saveData<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
