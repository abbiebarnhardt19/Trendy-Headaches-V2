//
//  SymptomImportRowView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//

import SwiftUI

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
