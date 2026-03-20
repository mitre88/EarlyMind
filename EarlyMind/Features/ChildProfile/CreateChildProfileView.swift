// CreateChildProfileView.swift
// Vista para crear o editar un perfil de hijo/a.
// Campos: nombre, fecha de nacimiento, foto (opcional).

import SwiftUI
import PhotosUI

struct CreateChildProfileView: View {

    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var childName: String = ""
    @State private var birthDate: Date = Calendar.current.date(
        byAdding: .month, value: -18, to: Date()
    )!
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var showPhotoOptions = false
    @State private var mochiMood: MochiMood = .idle
    @State private var nameFieldFocused = false

    private var canSave: Bool {
        !childName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var ageInMonths: Int {
        Calendar.current.dateComponents([.month], from: birthDate, to: Date()).month ?? 0
    }

    private var isEligibleForMCHAT: Bool {
        ageInMonths >= 16 && ageInMonths <= 30
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // Header con Mochi
                    VStack(spacing: 12) {
                        MochiWithPhrase(mood: mochiMood, size: 90)
                        Text("¿Quién es el pequeño/a que vas a monitorear?")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)

                    // Foto de perfil
                    VStack(spacing: 10) {
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            ZStack {
                                Circle()
                                    .fill(Color.emPrimary.opacity(0.12))
                                    .frame(width: 90, height: 90)

                                if let data = photoData, let uiImage = UIImage(data: data) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 90, height: 90)
                                        .clipShape(Circle())
                                } else {
                                    VStack(spacing: 4) {
                                        Image(systemName: "camera.circle.fill")
                                            .font(.largeTitle)
                                            .foregroundStyle(Color.emPrimary)
                                        Text("Foto (opcional)")
                                            .font(.system(.caption2, design: .rounded))
                                            .foregroundStyle(Color.emPrimary)
                                    }
                                }
                            }
                            .overlay(
                                Circle()
                                    .strokeBorder(Color.emPrimary.opacity(0.3), lineWidth: 1.5)
                            )
                        }
                        .onChange(of: selectedPhoto) { _, newPhoto in
                            Task {
                                if let data = try? await newPhoto?.loadTransferable(type: Data.self) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        photoData = data
                                        mochiMood = .happy
                                    }
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                }
                            }
                        }
                    }

                    // Formulario
                    VStack(spacing: 16) {
                        // Nombre
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Nombre")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                                .foregroundStyle(.secondary)

                            TextField("Nombre del niño/a", text: $childName)
                                .font(.system(.body, design: .rounded))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(Color(.secondarySystemBackground))
                                )
                                .onChange(of: childName) { _, _ in
                                    if !childName.isEmpty {
                                        withAnimation(.spring(response: 0.3)) {
                                            mochiMood = .encouraging
                                        }
                                    }
                                }
                        }

                        // Fecha de nacimiento
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Fecha de nacimiento")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                                .foregroundStyle(.secondary)

                            DatePicker(
                                "Nacimiento",
                                selection: $birthDate,
                                in: dateRange,
                                displayedComponents: .date
                            )
                            .datePickerStyle(.graphical)
                            .tint(Color.emPrimary)
                            .onChange(of: birthDate) { _, _ in
                                withAnimation(.spring(response: 0.3)) {
                                    mochiMood = .thinking
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    withAnimation(.spring(response: 0.3)) {
                                        mochiMood = .idle
                                    }
                                }
                            }

                            // Mostrar edad calculada
                            HStack(spacing: 6) {
                                Image(systemName: "calendar.badge.clock")
                                    .font(.caption)
                                    .foregroundStyle(Color.emPrimary)
                                Text("Edad: \(ageDisplayText)")
                                    .font(.system(.caption, design: .rounded, weight: .medium))
                                    .foregroundStyle(Color.emPrimary)
                                    .contentTransition(.numericText())
                                    .animation(.spring(response: 0.3), value: ageInMonths)

                                if isEligibleForMCHAT {
                                    Label("Elegible M-CHAT-R/F", systemImage: "checkmark.seal.fill")
                                        .font(.system(.caption2, design: .rounded, weight: .medium))
                                        .foregroundStyle(Color.emSecondary)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.emSecondary.opacity(0.1), in: Capsule())
                                }
                            }
                        }
                    }
                    .earlyMindCard()

                    // Botón guardar
                    Button {
                        saveProfile()
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Crear perfil")
                        }
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(canSave ? Color.emPrimary : Color.gray.opacity(0.3))
                                .shadow(
                                    color: canSave ? Color.emPrimary.opacity(0.35) : .clear,
                                    radius: 8, y: 3
                                )
                        )
                    }
                    .disabled(!canSave)
                    .scaleEffect(canSave ? 1.0 : 0.97)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: canSave)

                    // Nota de privacidad
                    HStack(spacing: 6) {
                        Image(systemName: "lock.shield.fill")
                            .font(.caption)
                            .foregroundStyle(Color.emSecondary)
                        Text("Todos los datos se guardan solo en este dispositivo. Nunca se comparten.")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, 16)
            }
            .navigationTitle("Nuevo perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if appState.hasCompletedOnboarding {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Cancelar") { dismiss() }
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var dateRange: ClosedRange<Date> {
        let fiveYearsAgo = Calendar.current.date(byAdding: .year, value: -5, to: Date())!
        return fiveYearsAgo...Date()
    }

    private var ageDisplayText: String {
        let months = ageInMonths
        let years = months / 12
        let rem = months % 12
        if years == 0 { return "\(months) meses" }
        if rem == 0 { return "\(years) año\(years > 1 ? "s" : "")" }
        return "\(years) año\(years > 1 ? "s" : ""), \(rem) mes\(rem > 1 ? "es" : "")"
    }

    private func saveProfile() {
        let profile = ChildProfile(
            name: childName.trimmingCharacters(in: .whitespacesAndNewlines),
            birthDate: birthDate,
            photoData: photoData
        )
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            appState.addChildProfile(profile)
            mochiMood = .excited
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            dismiss()
        }
    }
}

// MARK: - Preview

#Preview {
    CreateChildProfileView()
        .environment(AppState())
}
