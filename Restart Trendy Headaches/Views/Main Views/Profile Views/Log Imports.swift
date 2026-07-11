//
//  LogImportSheet.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/11/26.
//

import SwiftUI
import UniformTypeIdentifiers

struct LogImportSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var symptoms: [SymptomRecord] = []
    @State private var isLoadingSymptoms: Bool = true
    @State private var importStatus: [Int: SymptomImportStatus] = [:]
    @State private var scaleInputs: [Int: String] = [:]
    @State private var showingFilePicker: Bool = false
    @State private var activeSymptomId: Int? = nil
    @State private var showingRejectionDetail: SymptomImportStatus? = nil
    
    @FocusState private var isNumberFieldFocused: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                themeManager.currentTheme.background.ignoresSafeArea()
                
                SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                    .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                    .ignoresSafeArea()
                
                SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
                    .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    AppTitleText(text: "Import Logs")
                        .padding(.top, 20)
                    
                    AppBodyText(text: "Upload a CSV, TSV, JSON, or TXT file for any of your tracked symptoms. Duplicates will be automatically skipped.")
                        .font(.system(size: 13))
                        .opacity(0.8)
                        .padding(.horizontal, 30)
                        .multilineTextAlignment(.center)
                    
                    if isLoadingSymptoms {
                        Spacer()
                        ProgressView()
                            .tint(AppColors.cream)
                        Spacer()
                    } else if symptoms.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "waveform.path.ecg")
                                .font(.system(size: 44, weight: .light))
                                .foregroundColor(AppColors.cream.opacity(0.6))
                            Text("No symptoms yet")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(AppColors.cream)
                            Text("Add a symptom first, then come back to import logs.")
                                .font(.system(size: 13))
                                .foregroundColor(AppColors.cream.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 14) {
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
                                            if let status = importStatus[symptom.symptom_id] {
                                                showingRejectionDetail = status
                                            }
                                        },
                                        focusBinding: $isNumberFieldFocused
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 24)
                        }
                    }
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
                    .environmentObject(themeManager)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                isNumberFieldFocused = false
                hideKeyboard()
            }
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
    
    // MARK: - Upload File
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
                            state: .error("File contains severity \(filesMax) but your scale max is \(scaleMax). Increase the max or check your file."),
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
}
