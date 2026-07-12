//
//  Symtoms Components.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/12/26.
//

import SwiftUI

struct AddSymptomRow: View {
    @Binding var text: String
    let onSubmit: () -> Void
    
    private var isDisabled: Bool {
        text.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        HStack(spacing: 8) {
            TextField(
                "",
                text: $text,
                prompt: Text("e.g. Migraine").foregroundColor(AppColors.cream.opacity(0.4))
            )
            .foregroundColor(AppColors.cream)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(AppColors.cream.opacity(0.25), lineWidth: 1)
                    )
            )
            .onSubmit { onSubmit() }
            
            Button(action: onSubmit) {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(AppColors.darkGreenText)
                    .frame(width: 48, height: 48)
                    .background(Circle().fill(AppColors.cream))
            }
            .buttonStyle(.plain)
            .disabled(isDisabled)
            .opacity(isDisabled ? 0.5 : 1.0)
        }
        .padding(.horizontal, 36)
        .padding(.top, 20)
    }
}

struct SymptomViewList: View {
    let items: [String]
    let onRemove: (String) -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            ForEach(items, id: \.self) { item in
                HStack {
                    Text(item)
                        .font(.system(size: 15))
                        .foregroundColor(AppColors.cream)
                    
                    Spacer()
                    
                    Button(action: { onRemove(item) }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(AppColors.cream.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.08))
                )
            }
        }
        .padding(.horizontal, 36)
        .padding(.top, 20)
    }
}
