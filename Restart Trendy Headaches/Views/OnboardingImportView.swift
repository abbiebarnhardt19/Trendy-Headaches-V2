//
//  OnboardingImportView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/4/26.
//

import SwiftUI
import UniformTypeIdentifiers

struct OnboardingImportView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    @State private var symptoms: [SymptomRecord] = []
    @State private var isLoadingSymptoms: Bool = true
    @State private var isFinishing: Bool = false
    @State private var errorMessage: String? = nil
    
    // Per-symptom import status
    @State private var importStatus: [Int: SymptomImportStatus] = [:]
    @State private var scaleInputs: [Int: String] = [:]   // symptomId → scale max text
    
    // File picker state
    @State private var showingFilePicker: Bool = false
    @State private var activeSymptomId: Int? = nil
    
    // Rejection detail modal
    @State private var showingRejectionDetail: SymptomImportStatus? = nil
    
    var body: some View {
        ZStack {
            themeManager.currentTheme.background.ignoresSafeArea()
            
            // Waves
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: false)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.6, isTop: false)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Spacer().frame(height: 40)
                
                AppTitleText(text: "Import Your\nHistory")
                
                AppBodyText(text: "Optional: attach a file for each symptom to import past logs.")
                    .font(.system(size: 14))
                    .opacity(0.8)
                    .padding(.horizontal, 36)
                
                if isLoadingSymptoms {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: AppColors.cream))
                        .padding(.top, 40)
                    Spacer()
                } else if symptoms.isEmpty {
                    Spacer()
                    AppBodyText(text: "No symptoms found. Tap Finish to continue.")
                        .opacity(0.7)
                        .padding(.horizontal, 36)
                    Spacer()
                } else {
                    // List of symptom import rows
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(symptoms) { symptom in
                                SymptomImportRow(
                                    symptom: symptom,
                                    status: importStatus[symptom.symptom_id],
                                    scaleMax: Binding(
                                        get: { scaleInputs[symptom.symptom_id] ?? "10" },
                                        set: { scaleInputs[symptom.symptom_id] = $0 }
                                    ),
                                    onChooseFile: {
                                        activeSymptomId = symptom.symptom_id
                                        showingFilePicker = true
                                    },
                                    onShowRejections: {
                                        showingRejectionDetail = importStatus[symptom.symptom_id]
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 36)
                    }
                    .frame(maxHeight: 380)
                }
                
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 13))
                        .foregroundColor(AppColors.errorRed)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 36)
                }
                
                StyledLoadingButton(
                    title: "Finish",
                    isLoading: isFinishing,
                    isDisabled: false
                ) {
                    finishOnboarding()
                }
                .padding(.top, 8)
                
                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            await loadSymptoms()
        }
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: allowedFileTypes,
            allowsMultipleSelection: false
        ) { result in
            handleFileImport(result: result)
        }
        .sheet(item: $showingRejectionDetail) { status in
            RejectionDetailView(status: status)
        }
    }
    
    private var allowedFileTypes: [UTType] {
        var types: [UTType] = [.commaSeparatedText, .plainText, .json, .text]
        if let tsv = UTType(filenameExtension: "tsv") { types.append(tsv) }
        return types
    }
    
    // MARK: - Load Symptoms
    private func loadSymptoms() async {
        isLoadingSymptoms = true
        symptoms = await OnboardingFunctions.fetchUserSymptoms()
        isLoadingSymptoms = false
    }
    
    // MARK: - Handle File Import
    private func handleFileImport(result: Result<[URL], Error>) {
        guard let symptomId = activeSymptomId else { return }
        activeSymptomId = nil
        
        switch result {
        case .failure(let error):
            importStatus[symptomId] = SymptomImportStatus(
                symptomId: symptomId,
                fileName: "",
                state: .error(error.localizedDescription),
                validLogs: [],
                rejections: [],
                inserted: 0,
                skipped: 0
            )
        case .success(let urls):
            guard let url = urls.first else { return }
            processFile(url: url, symptomId: symptomId)
        }
    }
    
    private func processFile(url: URL, symptomId: Int) {
        let fileName = url.lastPathComponent
        
        // Read the user-entered scale (default to 10)
        let scaleText = scaleInputs[symptomId] ?? "10"
        let scaleMax = Int(scaleText) ?? 10
        
        // Validate scale
        guard scaleMax > 0 else {
            importStatus[symptomId] = SymptomImportStatus(
                symptomId: symptomId,
                fileName: fileName,
                state: .error("Scale max must be greater than 0"),
                validLogs: [],
                rejections: [],
                inserted: 0,
                skipped: 0
            )
            return
        }
        
        importStatus[symptomId] = SymptomImportStatus(
            symptomId: symptomId,
            fileName: fileName,
            state: .parsing,
            validLogs: [],
            rejections: [],
            inserted: 0,
            skipped: 0
        )
        
        Task {
            do {
                let parseResult = try LogFileParser.parse(fileURL: url)
                
                // Check if any values exceed the user's stated scale max
                if let filesMax = parseResult.maxSeverity, filesMax > scaleMax {
                    await MainActor.run {
                        importStatus[symptomId] = SymptomImportStatus(
                            symptomId: symptomId,
                            fileName: fileName,
                            state: .error("File contains values up to \(filesMax), but scale max is \(scaleMax). Increase the scale max and retry."),
                            validLogs: [],
                            rejections: parseResult.rejections,
                            inserted: 0,
                            skipped: 0
                        )
                    }
                    return
                }
                
                // Rescale to 1-10
                let rescaledLogs = LogFileParser.rescale(logs: parseResult.validLogs, fromMax: scaleMax)
                
                // Save
                let saveResult = await OnboardingFunctions.saveLogs(
                    symptomId: symptomId,
                    logs: rescaledLogs
                )
                
                await MainActor.run {
                    if let saveError = saveResult.error {
                        importStatus[symptomId] = SymptomImportStatus(
                            symptomId: symptomId,
                            fileName: fileName,
                            state: .error(saveError),
                            validLogs: rescaledLogs,
                            rejections: parseResult.rejections,
                            inserted: 0,
                            skipped: 0
                        )
                    } else {
                        importStatus[symptomId] = SymptomImportStatus(
                            symptomId: symptomId,
                            fileName: fileName,
                            state: .completed,
                            validLogs: rescaledLogs,
                            rejections: parseResult.rejections,
                            inserted: saveResult.inserted,
                            skipped: saveResult.skipped
                        )
                    }
                }
            } catch {
                await MainActor.run {
                    importStatus[symptomId] = SymptomImportStatus(
                        symptomId: symptomId,
                        fileName: fileName,
                        state: .error(error.localizedDescription),
                        validLogs: [],
                        rejections: [],
                        inserted: 0,
                        skipped: 0
                    )
                }
            }
        }
    }
    
    // MARK: - Finish
    private func finishOnboarding() {
        appState.showPostConfirmationOnboarding = false
        appState.isLoggedIn = true
    }
}

// MARK: - Symptom Import Status
struct SymptomImportStatus: Identifiable {
    let symptomId: Int
    let fileName: String
    let state: State
    let validLogs: [ParsedLog]
    let rejections: [ParseResult.Rejection]
    let inserted: Int
    let skipped: Int
    
    var id: Int{ symptomId }
    
    enum State {
        case parsing
        case completed
        case error(String)
    }
}
// MARK: - Symptom Import Row
struct SymptomImportRow: View {
    let symptom: SymptomRecord
    let status: SymptomImportStatus?
    @Binding var scaleMax: String
    let onChooseFile: () -> Void
    let onShowRejections: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Symptom name header
            Text(symptom.symptom_name)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(AppColors.cream)
            
            // Helper explanation (full width, readable)
            Text("What was the highest rating possible in your original log? We'll rescale your values to fit our 1–10 scale.")
                .font(.system(size: 12))
                .foregroundColor(AppColors.cream.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)
            
            // Scale input + Choose File — bottom row
            HStack(alignment: .center, spacing: 12) {
                // Scale input group
                HStack(spacing: 8) {
                    Text("Highest value:")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppColors.cream.opacity(0.85))
                    
                    TextField("10", text: $scaleMax)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .foregroundColor(AppColors.cream)
                        .font(.system(size: 15, weight: .semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 8)
                        .frame(width: 60)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(AppColors.cream.opacity(0.35), lineWidth: 1)
                                )
                        )
                }
                
                Spacer()
                
                // Choose File / Retry button
                Button(action: onChooseFile) {
                    HStack(spacing: 6) {
                        Image(systemName: status == nil ? "doc.badge.plus" : "arrow.clockwise")
                            .font(.system(size: 12, weight: .bold))
                        Text(status == nil ? "Choose File" : "Retry")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(AppColors.darkGreenText)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(RoundedRectangle(cornerRadius: 18).fill(AppColors.cream))
                }
                .buttonStyle(.plain)
            }
            
            // Status area (parsing / completed / error)
            if let status = status {
                Divider()
                    .background(AppColors.cream.opacity(0.15))
                    .padding(.vertical, 2)
                statusSection(status)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(AppColors.cream.opacity(0.1), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Status Section (keep your existing implementation)
    @ViewBuilder
    private func statusSection(_ status: SymptomImportStatus) -> some View {
        switch status.state {
        case .parsing:
            HStack(spacing: 8) {
                ProgressView().progressViewStyle(CircularProgressViewStyle(tint: AppColors.cream))
                Text("Parsing \(status.fileName)…")
                    .font(.system(size: 12))
                    .foregroundColor(AppColors.cream.opacity(0.8))
            }
        case .completed:
            VStack(alignment: .leading, spacing: 4) {
                Text("📄 \(status.fileName)")
                    .font(.system(size: 11))
                    .foregroundColor(AppColors.cream.opacity(0.7))
                
                Text("✅ Imported \(status.inserted) log\(status.inserted == 1 ? "" : "s")")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppColors.cream)
                
                if status.skipped > 0 {
                    Text("↩︎ Skipped \(status.skipped) duplicate\(status.skipped == 1 ? "" : "s")")
                        .font(.system(size: 11))
                        .foregroundColor(AppColors.cream.opacity(0.7))
                }
                
                if !status.rejections.isEmpty {
                    Button(action: onShowRejections) {
                        Text("⚠️ \(status.rejections.count) row\(status.rejections.count == 1 ? "" : "s") rejected — tap to view")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(AppColors.errorRed)
                            .underline()
                    }
                    .buttonStyle(.plain)
                }
            }
        case .error(let message):
            Text("❌ \(message)")
                .font(.system(size: 12))
                .foregroundColor(AppColors.errorRed)
        }
    }
}

// MARK: - Rejection Detail Modal
struct RejectionDetailView: View {
    let status: SymptomImportStatus
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        NavigationStack {
            ZStack {
                themeManager.currentTheme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Rejected Rows")
                            .font(.system(size: 22, weight: .semibold, design: .serif))
                            .foregroundColor(AppColors.cream)
                        
                        Text("These rows in \(status.fileName) couldn't be imported:")
                            .font(.system(size: 13))
                            .foregroundColor(AppColors.cream.opacity(0.8))
                            .padding(.bottom, 8)
                        
                        ForEach(Array(status.rejections.enumerated()), id: \.offset) { _, rejection in
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Row \(rejection.rowNumber)")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(AppColors.cream)
                                
                                Text(rejection.reason)
                                    .font(.system(size: 13))
                                    .foregroundColor(AppColors.errorRed)
                                
                                Text(rejection.rawContent)
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(AppColors.cream.opacity(0.6))
                                    .lineLimit(3)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white.opacity(0.08))
                            )
                        }
                    }
                    .padding(20)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(AppColors.cream)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

#Preview {
    NavigationStack {
        OnboardingImportView()
            .environmentObject(ThemeManager())
            .environmentObject(AppState())
    }
}
