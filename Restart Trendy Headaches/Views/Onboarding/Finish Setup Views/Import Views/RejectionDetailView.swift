//
//  RejectionDetailView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//
import SwiftUI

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
