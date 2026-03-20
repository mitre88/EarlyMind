// SettingsView.swift
// Configuración de la app: idioma, notificaciones, perfiles, exportar.

import SwiftUI

struct SettingsView: View {

    @Environment(AppState.self) private var appState
    @Environment(NotificationService.self) private var notifications

    @State private var showDeleteConfirm = false
    @State private var profileToDelete: ChildProfile?

    var body: some View {
        NavigationStack {
            List {
                // MARK: - Perfiles de hijos
                Section("Perfiles") {
                    ForEach(appState.childProfiles) { profile in
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.emMochi.opacity(0.3))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "person.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(Color.emMochi)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(profile.name)
                                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                                Text(profile.ageDisplayText)
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if appState.activeChildProfile?.id == profile.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.emPrimary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                appState.activeChildProfile = profile
                            }
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                profileToDelete = profile
                                showDeleteConfirm = true
                            } label: {
                                Label("Eliminar", systemImage: "trash")
                            }
                        }
                    }

                    NavigationLink(destination: CreateChildProfileView()) {
                        Label("Agregar hijo/a", systemImage: "plus.circle.fill")
                            .foregroundStyle(Color.emPrimary)
                    }
                }

                // MARK: - Notificaciones
                Section("Notificaciones") {
                    Toggle(isOn: Binding(
                        get: { notifications.isEnabled },
                        set: { notifications.isEnabled = $0 }
                    )) {
                        Label("Recordatorios diarios", systemImage: "bell.badge.fill")
                    }
                    .tint(Color.emPrimary)

                    if notifications.isEnabled {
                        HStack {
                            Label("7:00 AM — Recordatorio matutino", systemImage: "sunrise.fill")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                        HStack {
                            Label("7:00 PM — Recordatorio vespertino", systemImage: "moon.stars.fill")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // MARK: - Idioma
                Section("Idioma") {
                    ForEach(AppLanguage.allCases, id: \.rawValue) { language in
                        HStack {
                            Text(language.flag)
                            Text(language.displayName)
                                .font(.system(.subheadline, design: .rounded))
                            Spacer()
                            if appState.selectedLanguage == language {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.emPrimary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3)) {
                                appState.selectedLanguage = language
                            }
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }
                    }
                }

                // MARK: - Exportar datos
                Section("Exportar") {
                    NavigationLink(destination: ExportView()) {
                        Label("Exportar reporte PDF", systemImage: "doc.fill")
                            .foregroundStyle(Color.emPrimary)
                    }
                }

                // MARK: - Acerca de
                Section("Acerca de EarlyMind") {
                    HStack {
                        Text("Versión")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    .font(.system(.subheadline, design: .rounded))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Base científica")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        Text("M-CHAT-R/F: Robins et al. (2014) JAMA Pediatrics\nCDC Learn the Signs. Act Early (2022)\nBaron-Cohen (2000) Joint Attention theory")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                            .lineSpacing(2)
                    }

                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(Color.emWarning)
                        Text("Esta app es para screening y no reemplaza un diagnóstico profesional.")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }

                // MARK: - Mochi
                Section {
                    HStack {
                        Spacer()
                        MochiMascot(mood: .happy, size: 80)
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.large)
            .alert("Eliminar perfil", isPresented: $showDeleteConfirm) {
                Button("Cancelar", role: .cancel) { profileToDelete = nil }
                Button("Eliminar", role: .destructive) {
                    if let profile = profileToDelete {
                        withAnimation(.spring()) {
                            appState.removeChildProfile(profile)
                        }
                        profileToDelete = nil
                    }
                }
            } message: {
                Text("Se eliminarán todos los datos de \(profileToDelete?.name ?? "este perfil"). Esta acción no se puede deshacer.")
            }
        }
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
        .environment(AppState())
        .environment(NotificationService())
}
