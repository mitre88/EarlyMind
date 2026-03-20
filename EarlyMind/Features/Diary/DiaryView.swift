// DiaryView.swift
// Diario de comportamientos observados por los padres.
// Permite registrar señales positivas, neutras y de preocupación.
// Organizado por fecha con búsqueda y filtros por categoría.

import SwiftUI

struct DiaryView: View {

    @Environment(AppState.self) private var appState
    @Environment(ScreeningStore.self) private var store

    @State private var showAddEntry = false
    @State private var selectedDate = Date()
    @State private var filterCategory: BehaviorCategory?
    @State private var filterSeverity: BehaviorSeverity?
    @State private var searchText = ""

    var child: ChildProfile? { appState.activeChildProfile }

    private var filteredLogs: [BehaviorLogEntry] {
        guard let child else { return [] }
        var logs = store.behaviorLogs(for: child.id)

        if let category = filterCategory {
            logs = logs.filter { $0.category == category }
        }
        if let severity = filterSeverity {
            logs = logs.filter { $0.severity == severity }
        }
        if !searchText.isEmpty {
            logs = logs.filter {
                $0.observation.localizedCaseInsensitiveContains(searchText) ||
                $0.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        return logs
    }

    // Agrupar por fecha
    private var groupedLogs: [(String, [BehaviorLogEntry])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredLogs) { entry in
            calendar.startOfDay(for: entry.date)
        }
        return grouped
            .sorted { $0.key > $1.key }
            .map { (key, entries) in
                let label: String
                if calendar.isDateInToday(key) {
                    label = "Hoy"
                } else if calendar.isDateInYesterday(key) {
                    label = "Ayer"
                } else {
                    label = key.formatted(.dateTime.weekday(.wide).day().month(.wide))
                }
                return (label, entries.sorted { $0.date > $1.date })
            }
    }

    var body: some View {
        NavigationStack {
            Group {
                if groupedLogs.isEmpty && searchText.isEmpty && filterCategory == nil {
                    diaryEmptyState
                } else {
                    diaryList
                }
            }
            .navigationTitle("Diario")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Buscar observaciones")
            .toolbarTitleMenu {
                // Filtros de severidad
                Menu("Filtrar por tipo") {
                    Button("Todos", systemImage: "line.3.horizontal.decrease.circle") {
                        withAnimation { filterSeverity = nil }
                    }
                    ForEach([BehaviorSeverity.positive, .neutral, .concern], id: \.rawValue) { sev in
                        Button(sev.rawValue, systemImage: sev.icon) {
                            withAnimation { filterSeverity = sev }
                        }
                    }
                }
                // Filtros de categoría
                Menu("Filtrar por categoría") {
                    Button("Todas", systemImage: "square.grid.2x2") {
                        withAnimation { filterCategory = nil }
                    }
                    ForEach(BehaviorCategory.allCases, id: \.rawValue) { cat in
                        Button(cat.rawValue, systemImage: cat.icon) {
                            withAnimation { filterCategory = cat }
                        }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddEntry = true
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Color.emPrimary)
                    }
                }
            }
            .sheet(isPresented: $showAddEntry) {
                AddBehaviorEntryView()
            }
        }
    }

    // MARK: - Lista del diario

    private var diaryList: some View {
        List {
            // Filtros activos
            if filterCategory != nil || filterSeverity != nil {
                Section {
                    HStack {
                        if let category = filterCategory {
                            FilterChip(text: category.rawValue, icon: category.icon) {
                                withAnimation { filterCategory = nil }
                            }
                        }
                        if let severity = filterSeverity {
                            FilterChip(text: severity.rawValue, icon: severity.icon) {
                                withAnimation { filterSeverity = nil }
                            }
                        }
                        Spacer()
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
            }

            // Entradas agrupadas por fecha
            ForEach(groupedLogs, id: \.0) { dateLabel, entries in
                Section(dateLabel) {
                    ForEach(entries) { entry in
                        BehaviorLogDetailRow(entry: entry)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        store.deleteBehaviorLog(entry)
                                    }
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                } label: {
                                    Label("Eliminar", systemImage: "trash.fill")
                                }
                            }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Estado vacío

    private var diaryEmptyState: some View {
        VStack(spacing: 24) {
            MochiWithPhrase(mood: .encouraging, size: 100)

            VStack(spacing: 8) {
                Text("El diario está vacío")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                Text("Registra los comportamientos que observas cada día. Pequeñas notas hacen grandes diferencias.")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Button {
                showAddEntry = true
            } label: {
                Label("Primera entrada", systemImage: "plus.circle.fill")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.emPrimary))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Fila de entrada en el diario

struct BehaviorLogDetailRow: View {
    let entry: BehaviorLogEntry

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icono de categoría con color de severidad
            ZStack {
                Circle()
                    .fill(entry.severity.color.opacity(0.12))
                    .frame(width: 38, height: 38)
                Image(systemName: entry.category.icon)
                    .font(.subheadline)
                    .foregroundStyle(entry.severity.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(entry.category.rawValue)
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .foregroundStyle(entry.severity.color)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(entry.severity.color.opacity(0.1), in: Capsule())

                    Spacer()

                    Text(entry.date, style: .time)
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(.tertiary)
                }

                Text(entry.observation)
                    .font(.system(.subheadline, design: .rounded))
                    .fixedSize(horizontal: false, vertical: true)

                if let notes = entry.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                        .italic()
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Agregar nueva entrada

struct AddBehaviorEntryView: View {

    @Environment(AppState.self) private var appState
    @Environment(ScreeningStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCategory: BehaviorCategory = .eyeContact
    @State private var selectedSeverity: BehaviorSeverity = .neutral
    @State private var observation: String = ""
    @State private var notes: String = ""

    var canSave: Bool { !observation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                // Categoría
                Section("¿Qué observaste?") {
                    Picker("Categoría", selection: $selectedCategory) {
                        ForEach(BehaviorCategory.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }

                // Tipo
                Section("¿Cómo fue?") {
                    HStack(spacing: 0) {
                        ForEach([BehaviorSeverity.positive, .neutral, .concern], id: \.rawValue) { sev in
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedSeverity = sev
                                }
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: sev.icon)
                                        .font(.title3)
                                        .foregroundStyle(selectedSeverity == sev ? .white : sev.color)
                                    Text(sev.rawValue)
                                        .font(.system(.caption2, design: .rounded, weight: .medium))
                                        .foregroundStyle(selectedSeverity == sev ? .white : .primary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(selectedSeverity == sev ? sev.color : Color(.tertiarySystemBackground))
                                )
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, 2)
                        }
                    }
                }

                // Descripción
                Section("Describe lo que observaste") {
                    TextEditor(text: $observation)
                        .frame(minHeight: 80)
                        .font(.system(.body, design: .rounded))
                }

                // Notas adicionales
                Section("Notas adicionales (opcional)") {
                    TextField("Contexto, hora, circunstancias...", text: $notes)
                        .font(.system(.body, design: .rounded))
                }

                // Sugerencias de texto
                Section("Sugerencias rápidas") {
                    let suggestions = quickSuggestions(for: selectedCategory)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(suggestions, id: \.self) { suggestion in
                                Button {
                                    observation = suggestion
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                } label: {
                                    Text(suggestion)
                                        .font(.system(.caption, design: .rounded))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.emPrimary.opacity(0.1), in: Capsule())
                                        .foregroundStyle(Color.emPrimary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .navigationTitle("Nueva entrada")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar") {
                        saveEntry()
                    }
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundStyle(canSave ? Color.emPrimary : Color.gray)
                    .disabled(!canSave)
                }
            }
        }
    }

    private func saveEntry() {
        guard let child = appState.activeChildProfile, canSave else { return }
        let entry = BehaviorLogEntry(
            childId: child.id,
            category: selectedCategory,
            observation: observation.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: notes.isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines),
            severity: selectedSeverity
        )
        store.addBehaviorLog(entry)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }

    private func quickSuggestions(for category: BehaviorCategory) -> [String] {
        switch category {
        case .eyeContact:
            return ["Mantuvo contacto visual al hablarle", "Evitó el contacto visual", "Solo miraba brevemente"]
        case .nameResponse:
            return ["Respondió al llamarlo/a", "No respondió al nombre", "Respondió a la segunda vez"]
        case .socialSmile:
            return ["Sonrió espontáneamente", "Devolvió la sonrisa", "No sonrió al interactuar"]
        case .pointing:
            return ["Señaló para pedir algo", "Señaló para mostrar algo", "No señala aún"]
        case .imitation:
            return ["Imitó aplausos", "Imitó decir adiós", "Imitó un sonido"]
        case .symbolicPlay:
            return ["Jugó con imaginación", "Usó objetos de forma creativa", "Juego repetitivo solamente"]
        case .language:
            return ["Dijo una palabra nueva", "Balbuceo con variación", "Señala con sonidos"]
        case .sensory:
            return ["Reacción intensa a ruidos", "Sensible a texturas", "Toleró bien los estímulos"]
        case .repetitive:
            return ["Alineó objetos repetidamente", "Movimientos con las manos", "Rutinas muy rígidas"]
        case .social:
            return ["Jugó cerca de otros niños", "Se interesó en un niño", "Prefirió jugar solo/a"]
        case .motor:
            return ["Dio pasos nuevos", "Subió muebles solo/a", "Coordinación mejorada"]
        case .other:
            return ["Algo nuevo hoy", "Comportamiento diferente", "Situación importante"]
        }
    }
}

// MARK: - Componentes auxiliares

struct FilterChip: View {
    let text: String
    let icon: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.system(.caption, design: .rounded, weight: .medium))
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
            }
        }
        .foregroundStyle(Color.emPrimary)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.emPrimary.opacity(0.1), in: Capsule())
    }
}

// MARK: - Preview

#Preview {
    DiaryView()
        .environment(AppState())
        .environment(ScreeningStore())
}
