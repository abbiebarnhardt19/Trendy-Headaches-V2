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
// MARK: - Symptom Import Row
struct SymptomImportRow: View {
    let symptom: SymptomRecord
    let status: SymptomImportStatus?
    @Binding var scaleMax: String
    let onChooseFile: () -> Void
    let onUpload: () -> Void
    let onShowRejections: () -> Void

    var focusBinding: FocusState<Bool>.Binding
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Symptom name + scale input on the same row
            HStack(alignment: .center) {
                Text(symptom.symptom_name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(AppColors.cream)
                
                Spacer()
                
                // Compact scale input
                HStack(spacing: 6) {
                    Text("Max:")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(AppColors.cream.opacity(0.7))
                    
                    TextField("10", text: $scaleMax)
                        .keyboardType(.numberPad)
                        .focused(focusBinding)
                        .multilineTextAlignment(.center)
                        .foregroundColor(AppColors.cream)
                        .font(.system(size: 14, weight: .semibold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 6)
                        .frame(width: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(AppColors.cream.opacity(0.3), lineWidth: 1)
                                )
                        )
                }
            }
            
            // File action row
            HStack(spacing: 10) {
                // File name (or placeholder)
                HStack(spacing: 6) {
                    Image(systemName: status?.fileURL == nil ? "doc" : "paperclip")
                        .font(.system(size: 11))
                        .foregroundColor(AppColors.cream.opacity(0.6))
                    
                    Text(status?.fileURL == nil ? "No file attached" : status?.fileName ?? "")
                        .font(.system(size: 12))
                        .foregroundColor(AppColors.cream.opacity(status?.fileURL == nil ? 0.5 : 0.85))
                        .italic(status?.fileURL == nil)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                
                Spacer()
                
                // Choose / Change file button
                Button(action: onChooseFile) {
                    HStack(spacing: 5) {
                        Image(systemName: status?.fileURL == nil ? "doc.badge.plus" : "arrow.triangle.2.circlepath")
                            .font(.system(size: 11, weight: .bold))
                        Text(status?.fileURL == nil ? "Choose" : "Change")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(AppColors.darkGreenText)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(RoundedRectangle(cornerRadius: 14).fill(AppColors.cream))
                }
                .buttonStyle(.plain)
                
                // Upload button (only when a file is attached)
                if let status = status, status.fileURL != nil, canUpload(status: status) {
                    Button(action: onUpload) {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 12, weight: .bold))
                            Text(uploadButtonLabel(status: status))
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundColor(AppColors.darkGreenText)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(RoundedRectangle(cornerRadius: 14).fill(AppColors.cream))
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Status area (only appears when there's something to show)
            if let status = status {
                statusSection(status)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(AppColors.cream.opacity(0.1), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Helpers
    private func canUpload(status: SymptomImportStatus) -> Bool {
        switch status.state {
        case .readyToUpload, .error, .completed: return true
        case .parsing: return false
        }
    }
    
    private func uploadButtonLabel(status: SymptomImportStatus) -> String {
        switch status.state {
        case .completed: return "Re-Upload"
        case .error: return "Retry"
        default: return "Upload"
        }
    }
    
    // MARK: - Status Section
    @ViewBuilder
    private func statusSection(_ status: SymptomImportStatus) -> some View {
        switch status.state {
        case .readyToUpload:
            HStack(spacing: 6) {
                Image(systemName: "arrow.right.circle")
                    .font(.system(size: 11))
                    .foregroundColor(AppColors.cream.opacity(0.6))
                Text("Ready — tap Upload when your scale max is set")
                    .font(.system(size: 11))
                    .foregroundColor(AppColors.cream.opacity(0.7))
            }
        case .parsing:
            HStack(spacing: 8) {
                ProgressView().progressViewStyle(CircularProgressViewStyle(tint: AppColors.cream))
                Text("Processing…")
                    .font(.system(size: 12))
                    .foregroundColor(AppColors.cream.opacity(0.8))
            }
        case .completed:
            VStack(alignment: .leading, spacing: 3) {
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
                .fixedSize(horizontal: false, vertical: true)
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
