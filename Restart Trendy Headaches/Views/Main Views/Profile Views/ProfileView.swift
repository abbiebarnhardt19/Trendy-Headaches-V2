//
//  ProfileView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/10/26.
//

import SwiftUI
internal import Auth
import Supabase

struct ProfileView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    // Halo menu state
    @State private var isHaloExpanded: Bool = false
    
    // Action states
    @State private var showLogoutConfirmation: Bool = false
    @State private var showDeleteConfirmation: Bool = false
    @State private var showDataPolicy: Bool = false
    @State private var isLoggingOut: Bool = false
    @State private var isDeleting: Bool = false
    
    // Section navigation
    @State private var showThemeEditor: Bool = false
    @State private var showSymptomsEditor: Bool = false
    @State private var showMedicationsEditor: Bool = false
    @State private var showImportLogs: Bool = false
    
    // Data
    @State private var symptoms: [SymptomRecord] = []
    @State private var medications: [MedicationRecord] = []
    @State private var isLoadingData: Bool = true
    @State private var errorMessage: String? = nil
    
    var body: some View {
        ZStack {
            ProfileBackground()
            
            Spacer().frame(height: 40)
            // --- MAIN CONTENT ---
            ScrollView {
                VStack(spacing:15){
                    // Header
                    AppTitleText(text: "Profile")
                    
                    // Theme Section
                    profileSection(title: "Color Theme", icon: "paintpalette.fill")
                        { currentThemePreview} action: {showThemeEditor = true}
                    
                    // Symptoms Section
                    profileSection( title: "Symptoms", icon: "waveform.path.ecg", count: symptoms.count)
                        {summaryText(symptoms.isEmpty ? "No symptoms tracked"
                                : symptoms.prefix(3).map { $0.symptom_name }.joined(separator: ", ")
                                    + (symptoms.count > 3 ? "…" : "")) }
                        action: {showSymptomsEditor = true}
                    
                    // Medications Section
                    profileSection( title: "Medications", icon: "pills.fill", count: medications.count)
                        {summaryText(medications.isEmpty ? "No medications tracked"
                                : medications.prefix(3).map { $0.medication_name }.joined(separator: ", ")
                                    + (medications.count > 3 ? "…" : ""))}
                        action: {showMedicationsEditor = true}
                    
                    // Import Logs Section
                    profileSection(title: "Import Logs", icon: "square.and.arrow.down.fill" )
                        {summaryText("Upload historical symptom data from a file")}
                        action: {showImportLogs = true}
                    
                    if let errorMessage = errorMessage {
                        AppErrorText(text:errorMessage)
                    }
                    
                    Spacer(minLength: 120) // Space for floating button
                }
                .padding(.horizontal, 20)
            }
            
            // --- FLOATING HALO BUTTON ---
            haloMenuOverlay
        }
        .task {
            await loadProfileData()
        }
        .sheet(isPresented: $showDataPolicy) {
            DataPolicyView()
        }
        .sheet(isPresented: $showImportLogs) {
            LogImportSheet()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showThemeEditor) {
            ThemeEditorSheet()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showSymptomsEditor, onDismiss: {
            Task { await loadProfileData() }
        }) {
            SymptomsEditorSheet()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showMedicationsEditor, onDismiss: {
            Task { await loadProfileData() }
        }) {
            MedicationsListSheet()
                .environmentObject(themeManager)
        }
        .confirmationDialog(
            "Are you sure you want to log out?",
            isPresented: $showLogoutConfirmation,
            titleVisibility: .visible
        ) {
            Button("Log Out", role: .destructive) {
                Task { await performLogout() }
            }
            Button("Cancel", role: .cancel) { }
        }
        .confirmationDialog(
            "Delete your account? This permanently removes all your data and cannot be undone.",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Account", role: .destructive) {
                Task { await performDeleteAccount() }
            }
            Button("Cancel", role: .cancel) { }
        }
    }
    
    // MARK: - Section Card
    @ViewBuilder
    private func profileSection<Content: View>(
        title: String,
        icon: String,
        count: Int? = nil,
        @ViewBuilder content: () -> Content,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.cream)
                    
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(AppColors.cream)
                    
                    if let count = count {
                        Text("\(count)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(AppColors.darkGreenText)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                Capsule().fill(AppColors.cream.opacity(0.85))
                            )
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppColors.cream.opacity(0.6))
                }
                
                content()
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Theme Preview
    private var currentThemePreview: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(themeManager.currentTheme.background)
                .frame(width: 28, height: 28)
                .overlay(Circle().stroke(AppColors.cream.opacity(0.6), lineWidth: 1))
            Circle()
                .fill(themeManager.currentTheme.waveDark)
                .frame(width: 28, height: 28)
                .overlay(Circle().stroke(AppColors.cream.opacity(0.6), lineWidth: 1))
            Circle()
                .fill(themeManager.currentTheme.waveLight)
                .frame(width: 28, height: 28)
                .overlay(Circle().stroke(AppColors.cream.opacity(0.6), lineWidth: 1))
            
            Text(themeManager.currentTheme.rawValue.capitalized)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(AppColors.cream.opacity(0.85))
                .padding(.leading, 6)
            
            Spacer()
        }
    }
    
    private func summaryText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14))
            .foregroundColor(AppColors.cream.opacity(0.75))
            .lineLimit(2)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Halo Menu (Floating Button)
    private var haloMenuOverlay: some View {
        GeometryReader { geo in
            ZStack {
                // Dim background when expanded
                if isHaloExpanded {
                    Color.black.opacity(0.35)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                                isHaloExpanded = false
                            }
                        }
                        .transition(.opacity)
                }
                
                // Halo buttons arranged in an arc around the bottom-right FAB
                ZStack {
                    // Log Out — top of arc
                    haloButton(
                        icon: "rectangle.portrait.and.arrow.right",
                        label: "Log Out",
                        tint: Color.red.opacity(0.85),
                        angle: 180 // straight up (arc measured from +x axis, going counter-clockwise in screen space)
                    ) {
                        collapseHaloThen { showLogoutConfirmation = true }
                    }
                    
                    // Delete Account — upper-left of arc
                    haloButton(
                        icon: "trash.fill",
                        label: "Delete",
                        tint: Color.red.opacity(0.95),
                        angle: 225
                    ) {
                        collapseHaloThen { showDeleteConfirmation = true }
                    }
                    
                    // Data Policy — left of arc
                    haloButton(
                        icon: "doc.text.fill",
                        label: "Policy",
                        tint: themeManager.currentTheme.waveDark,
                        angle: 270
                    ) {
                        collapseHaloThen { showDataPolicy = true }
                    }
                }
                .position(x: geo.size.width - 44, y: geo.size.height - 44)
                
                // The main FAB
                Button(action: {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                        isHaloExpanded.toggle()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(AppColors.cream)
                            .frame(width: 60, height: 60)
                            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                        
                        Image(systemName: isHaloExpanded ? "xmark" : "gearshape.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(AppColors.darkGreenText)
                            .rotationEffect(.degrees(isHaloExpanded ? 90 : 0))
                    }
                }
                .buttonStyle(.plain)
                .position(x: geo.size.width - 44, y: geo.size.height - 44)
                .disabled(isLoggingOut || isDeleting)
            }
        }
    }
    
    // MARK: - Individual Halo Button
    @ViewBuilder
    private func haloButton(
        icon: String,
        label: String,
        tint: Color,
        angle: Double,
        action: @escaping () -> Void
    ) -> some View {
        let radius: CGFloat = 95
        let radians = angle * .pi / 180
        let offsetX = cos(radians) * radius
        let offsetY = sin(radians) * radius
        
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(tint)
                        .frame(width: 52, height: 52)
                        .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
                        .overlay(
                            Circle().stroke(AppColors.cream.opacity(0.4), lineWidth: 1)
                        )
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(AppColors.cream)
                }
                
                Text(label)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(AppColors.cream)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule().fill(Color.black.opacity(0.4))
                    )
            }
        }
        .buttonStyle(.plain)
        .offset(x: isHaloExpanded ? offsetX : 0, y: isHaloExpanded ? offsetY : 0)
        .opacity(isHaloExpanded ? 1 : 0)
        .scaleEffect(isHaloExpanded ? 1 : 0.3)
        .animation(.spring(response: 0.45, dampingFraction: 0.7), value: isHaloExpanded)
    }
    
    private func collapseHaloThen(_ action: @escaping () -> Void) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            isHaloExpanded = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            action()
        }
    }
    
    // MARK: - Data Loading
    // MARK: - Data Loading
    private func loadProfileData() async {
        isLoadingData = true
        defer { isLoadingData = false }
        
        // Fetch both in parallel for speed
        async let fetchedSymptoms = OnboardingFunctions.fetchUserSymptoms()
        async let fetchedMedications = MedicationFunctions.fetchMedications()
        
        symptoms = await fetchedSymptoms
        medications = await fetchedMedications
        
        print("📊 Profile loaded: \(symptoms.count) symptoms, \(medications.count) medications")
    }
    
    // MARK: - Actions
    private func performLogout() async {
        isLoggingOut = true
        defer { isLoggingOut = false }
        
        do {
            try await SupabaseManager.shared.signOut()
            appState.isLoggedIn = false
            print("✅ Signed out")
        } catch {
            errorMessage = "Sign out failed: \(error.localizedDescription)"
            print("❌ Sign out failed: \(error)")
        }
    }
    
    private func performDeleteAccount() async {
        isDeleting = true
        defer { isDeleting = false }
        
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                errorMessage = "Not logged in."
                return
            }
            
            // Delete user data from your tables (RLS should scope to this user)
            try await SupabaseManager.shared.client
                .from("Symptoms")
                .delete()
                .eq("user_id", value: userId.uuidString)
                .execute()
            
            try await SupabaseManager.shared.client
                .from("Medications")
                .delete()
                .eq("user_id", value: userId.uuidString)
                .execute()
            
            try await SupabaseManager.shared.client
                .from("Users")
                .delete()
                .eq("user_id", value: userId.uuidString)
                .execute()
            
            // Note: Deleting the auth user itself requires a server-side admin call.
            // For now, sign out — you'll need an Edge Function for full auth deletion.
            try await SupabaseManager.shared.signOut()
            appState.isLoggedIn = false
            print("Account data deleted and signed out")
        } catch {
            errorMessage = "Delete failed: \(error.localizedDescription)"
            print(" Delete failed: \(error)")
        }
    }
}

#Preview {
    let themeManager = ThemeManager()
    themeManager.setTheme(.pink)
    
    return ProfileView()
        .environmentObject(themeManager)
        .environmentObject(AppState())
}
