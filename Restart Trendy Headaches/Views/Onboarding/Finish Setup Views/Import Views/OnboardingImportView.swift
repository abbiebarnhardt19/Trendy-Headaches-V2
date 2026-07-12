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
            OnboardingImportBackground()
            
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
                        AppTitleText(text: "Import Your\nHistory")
                        
                        VStack (spacing: 20){
                            
                            AppInfoCard(icon: "doc.text.magnifyingglass", title: "Import Guide", description: "Attach a CSV, JSON, or TXT file. We auto-detect **date** and **severity** columns, and rescale values to our **1–10 scale** using the max value you enter.")
                            
                            EmptyStateView( icon: "list.bullet.clipboard", heading: "No Symptoms Found", subtitle: "You haven't added any symptoms to track yet. You can skip this and add them later in settings.",  iconSize: 38)

                            if let errorMessage = errorMessage { AppErrorText(text:errorMessage) }
                            
                            StyledLoadingButton(title: "Finish",  isLoading: isFinishing, isDisabled: false ) {  finishOnboarding() }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 32)
                        
                    }else {
                        // Flexible ScrollView (Removed the 380 maxHeight)
                        ScrollView {
                            // --- HEADER SECTION ---
                            AppTitleText(text: "Import Your\nHistory")
                            
                            VStack(spacing: 20) {
                                
                                AppInfoCard(icon: "doc.text.magnifyingglass", title: "Import Guide", description: "Attach a CSV, JSON, or TXT file. We auto-detect **date** and **severity** columns, and rescale values to our **1–10 scale** using the max value you enter.")
                                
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
                                
                                if let errorMessage = errorMessage { AppErrorText(text:errorMessage) }
                                    
                                StyledLoadingButton(title: "Finish", isLoading: isFinishing,  isDisabled: false ) {  finishOnboarding()}
                            }
                            .padding(.bottom, 30)
                        }
                        .padding(.horizontal, 32)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .contentShape(Rectangle())
        .onTapGesture { dismissKeyboard() }
        .task { await loadSymptoms() }
        .fileImporter( isPresented: $showingFilePicker, allowedContentTypes: allowedFileTypes, allowsMultipleSelection: false) { result in handleFileImport(result: result) }
        .sheet(item: $showingRejectionDetail) { status in RejectionDetailView(status: status) }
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
            importStatus[symptomId] = SymptomImportStatus( symptomId: symptomId, fileURL: nil, fileName: "", state: .error(error.localizedDescription), validLogs: [], rejections: [], inserted: 0, skipped: 0)
        
        case .success(let urls):
            guard let url = urls.first else { return }
            // Just store the file, don't process
            importStatus[symptomId] = SymptomImportStatus(symptomId: symptomId, fileURL: url, fileName: url.lastPathComponent, state: .readyToUpload, validLogs: [], rejections: [],  inserted: 0, skipped: 0)
        }
    }
    
    private func uploadFile(symptomId: Int) {
        guard let status = importStatus[symptomId],
              let url = status.fileURL else { return }
        
        let fileName = status.fileName
        let scaleText = scaleInputs[symptomId] ?? "10"
        let scaleMax = Int(scaleText) ?? 10
        
        guard scaleMax > 0 else {
            importStatus[symptomId] = SymptomImportStatus(symptomId: symptomId, fileURL: url, fileName: fileName, state: .error("Scale max must be greater than 0"), validLogs: [], rejections: [], inserted: 0, skipped: 0)
            return
        }
        
        importStatus[symptomId] = SymptomImportStatus(symptomId: symptomId, fileURL: url, fileName: fileName, state: .parsing, validLogs: [], rejections: [], inserted: 0, skipped: 0 )
        
        Task {
            do {
                let parseResult = try LogFileParser.parse(fileURL: url)
                
                if let filesMax = parseResult.maxSeverity, filesMax > scaleMax {
                    await MainActor.run {
                        importStatus[symptomId] = SymptomImportStatus(symptomId: symptomId, fileURL: url, fileName: fileName, state: .error("File contains values up to \(filesMax), but scale max is \(scaleMax). Increase the scale max and retry."), validLogs: [], rejections: parseResult.rejections, inserted: 0, skipped: 0 )
                    }
                    return
                }
                
                let rescaledLogs = LogFileParser.rescale(logs: parseResult.validLogs, fromMax: scaleMax)
                let saveResult = await OnboardingFunctions.saveLogs(symptomId: symptomId, logs: rescaledLogs)
                
                await MainActor.run {
                    if let saveError = saveResult.error {
                        importStatus[symptomId] = SymptomImportStatus(symptomId: symptomId, fileURL: url, fileName: fileName, state: .error(saveError), validLogs: rescaledLogs, rejections: parseResult.rejections, inserted: 0, skipped: 0)
                    } else {
                        importStatus[symptomId] = SymptomImportStatus(symptomId: symptomId, fileURL: url, fileName: fileName, state: .completed, validLogs: rescaledLogs, rejections: parseResult.rejections, inserted: saveResult.inserted, skipped: saveResult.skipped )
                    }
                }
            } catch {
                await MainActor.run {
                    importStatus[symptomId] = SymptomImportStatus(symptomId: symptomId, fileURL: url, fileName: fileName, state: .error(error.localizedDescription), validLogs: [], rejections: [], inserted: 0, skipped: 0 )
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


#Preview("With Symptoms") {
    NavigationStack {
        OnboardingImportView(previewSymptoms: [SymptomRecord(symptom_id: 1, symptom_name: "Migraine"), SymptomRecord(symptom_id: 2, symptom_name: "Nausea"), SymptomRecord(symptom_id: 3, symptom_name: "Fatigue") ])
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
