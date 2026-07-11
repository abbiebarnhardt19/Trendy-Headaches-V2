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
    
    @FocusState private var isNumberFieldFocused: Bool
    
    var previewSymptoms: [SymptomRecord]? = nil
    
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
            
            VStack(spacing: 0) { // Changed to 0 for precise control with spacers
                Spacer().frame(height: 90)

                // --- MAIN CONTENT AREA ---
                Group {
                    if isLoadingSymptoms {
                        VStack {
                            Spacer()
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: AppColors.cream))
                            Spacer()
                        }
                    } else if symptoms.isEmpty {
                        Spacer().frame(height: 20)
                        
                        AppTitleText(text: "Import Your\nHistory")
                        
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 10) {
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.system(size: 18))
                                    .foregroundColor(AppColors.cream)
                                
                                Text("Import Guide")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(AppColors.cream)
                            }
                            
                            Text("Attach a CSV, JSON, or TXT file. We auto-detect **date** and **severity** columns, and rescale values to our **1–10 scale** using the max value you enter.")
                                .font(.system(size: 13))
                                .foregroundColor(AppColors.cream.opacity(0.8))
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.06))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)
                                )
                        )
                        .padding(.bottom, 20)
                        .padding(.horizontal, 32)
                        
                        VStack(spacing: 20) {
                            Image(systemName: "list.bullet.clipboard")
                                .font(.system(size: 48, weight: .thin))
                                .foregroundColor(AppColors.cream.opacity(0.3))
                            
                            VStack(spacing: 8) {
                                Text("No Symptoms Found")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(AppColors.cream)
                                    .multilineTextAlignment(.center)
                                
                                Text("You haven't added any symptoms to track yet. You can skip this and add them later in settings.")
                                    .font(.system(size: 14))
                                    .foregroundColor(AppColors.cream.opacity(0.6))
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .lineLimit(nil)
                            }
                            .padding(.horizontal, 24)
                        }
                        .padding(.vertical, 28)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.03))
                        )
                        .padding(.horizontal, 32)
                        
                        VStack(spacing: 12) {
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
                        }
                        .padding(.vertical, 30)
                        
                        Spacer()
                    }else {
                        // Flexible ScrollView (Removed the 380 maxHeight)
                        ScrollView {
                            // --- HEADER SECTION ---
                            AppTitleText(text: "Import Your\nHistory")
                            
                            VStack(spacing: 20) {
                                // Integrated Guide Box
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack(spacing: 10) {
                                        Image(systemName: "doc.text.magnifyingglass")
                                            .font(.system(size: 18))
                                            .foregroundColor(AppColors.cream)
                                        
                                        Text("Import Guide")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(AppColors.cream)
                                    }
                                    
                                    Text("Attach a CSV, JSON, or TXT file. We auto-detect **date** and **severity** columns, and rescale values to our **1–10 scale** using the max value you enter.")
                                        .font(.system(size: 13))
                                        .foregroundColor(AppColors.cream.opacity(0.8))
                                        .lineSpacing(3)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.white.opacity(0.06))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)
                                        )
                                )
                                
                                // Symptom Rows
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
                                        onUpload: {
                                            uploadFile(symptomId: symptom.symptom_id)
                                        },
                                        onShowRejections: {
                                            showingRejectionDetail = importStatus[symptom.symptom_id]
                                        },
                                        focusBinding: $isNumberFieldFocused
                                    )
                                }
                                VStack(spacing: 12) {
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
                                }
                                .padding(.bottom, 30)
                            }
                            .padding(.horizontal, 32)
                            }
                           
                            .padding(.bottom, 20)
                        }
                        
                    }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isNumberFieldFocused = false
                }
                .foregroundColor(AppColors.cream)
                .fontWeight(.semibold)
            }
        }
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
        .contentShape(Rectangle())
        .onTapGesture {
            isNumberFieldFocused = false
            hideKeyboard()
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
        
        if let previewSymptoms = previewSymptoms {
            symptoms = previewSymptoms
            isLoadingSymptoms = false
            return
        }

        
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
                fileURL: nil,
                fileName: "",
                state: .error(error.localizedDescription),
                validLogs: [],
                rejections: [],
                inserted: 0,
                skipped: 0
            )
        case .success(let urls):
            guard let url = urls.first else { return }
            // Just store the file, don't process
            importStatus[symptomId] = SymptomImportStatus(
                symptomId: symptomId,
                fileURL: url,
                fileName: url.lastPathComponent,
                state: .readyToUpload,
                validLogs: [],
                rejections: [],
                inserted: 0,
                skipped: 0
            )
        }
    }
    
    private func uploadFile(symptomId: Int) {
        guard let status = importStatus[symptomId],
              let url = status.fileURL else { return }
        
        let fileName = status.fileName
        let scaleText = scaleInputs[symptomId] ?? "10"
        let scaleMax = Int(scaleText) ?? 10
        
        guard scaleMax > 0 else {
            importStatus[symptomId] = SymptomImportStatus(
                symptomId: symptomId,
                fileURL: url,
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
            fileURL: url,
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
                
                if let filesMax = parseResult.maxSeverity, filesMax > scaleMax {
                    await MainActor.run {
                        importStatus[symptomId] = SymptomImportStatus(
                            symptomId: symptomId,
                            fileURL: url,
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
                
                let rescaledLogs = LogFileParser.rescale(logs: parseResult.validLogs, fromMax: scaleMax)
                let saveResult = await OnboardingFunctions.saveLogs(symptomId: symptomId, logs: rescaledLogs)
                
                await MainActor.run {
                    if let saveError = saveResult.error {
                        importStatus[symptomId] = SymptomImportStatus(
                            symptomId: symptomId,
                            fileURL: url,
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
                            fileURL: url,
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
                        fileURL: url,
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
    let fileURL: URL?
    let fileName: String
    let state: State
    let validLogs: [ParsedLog]
    let rejections: [ParseResult.Rejection]
    let inserted: Int
    let skipped: Int
    
    var id: Int{ symptomId }
    
    enum State {
        case readyToUpload
        case parsing
        case completed
        case error(String)
    }
}

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

#Preview("With Symptoms") {
    NavigationStack {
        OnboardingImportView(previewSymptoms: [
            SymptomRecord(symptom_id: 1, symptom_name: "Migraine"),
            SymptomRecord(symptom_id: 2, symptom_name: "Nausea"),
            SymptomRecord(symptom_id: 3, symptom_name: "Fatigue")
        ])
        .environmentObject(ThemeManager())
        .environmentObject(AppState())
    }
}

#Preview("Empty State") {
    NavigationStack {
        OnboardingImportView(previewSymptoms: [])
            .environmentObject(ThemeManager())
            .environmentObject(AppState())
    }
}
