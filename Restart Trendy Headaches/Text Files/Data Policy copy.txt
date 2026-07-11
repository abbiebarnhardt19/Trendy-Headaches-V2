//
//  Data Policy.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/7/26.
//

import Foundation

enum DataPolicyContent {
    static let lastUpdated = "July 7, 2026"
    
    static let fullPolicy = """
    RESTART TRENDY HEADACHES — DATA & PRIVACY POLICY
    
    Last Updated: \(lastUpdated)
    
    Welcome to Restart Trendy Headaches ("we," "our," or "the App"). Your privacy and the security of your health information are our top priorities. This Data Policy explains what information we collect, how we use it, and the choices you have.
    
    By creating an account, you acknowledge that you have read and agree to the terms below.
    
    
    1. INFORMATION WE COLLECT
    
    When you use the App, we collect the following categories of information:
    
    • Account Information: Your email address and encrypted password, used solely to authenticate your access to the App.
    
    • Health Information: Data you voluntarily enter, including but not limited to:
      – Headache and symptom logs (frequency, severity, duration, triggers, notes)
      – Medication records (name, dosage, frequency, start/end dates)
      – Symptom-to-medication associations
      – Any additional notes or observations you choose to log
    
    • Usage Data: Basic technical information such as app version, device type, and crash logs, used to improve app performance and reliability.
    
    We do NOT collect: your name, address, phone number, precise location, contacts, or any information beyond what you explicitly enter into the App.
    
    
    2. HOW WE USE YOUR INFORMATION
    
    Your data is used exclusively to:
    
    • Provide the core functionality of the App (logging, tracking, and displaying your health data)
    • Authenticate your account and keep it secure
    • Sync your data across your devices
    • Improve app performance through anonymous, aggregated usage analytics
    
    We do NOT use your data for advertising, marketing, or any purpose unrelated to providing the App's services.
    
    
    3. HOW YOUR DATA IS STORED AND PROTECTED
    
    Your data is stored securely using Supabase, an industry-standard backend platform. We implement the following protections:
    
    • Encryption in transit (TLS/HTTPS) for all data sent between your device and our servers
    • Encryption at rest for data stored on our servers
    • Row-Level Security policies ensuring that only YOU can access YOUR data
    • Secure password hashing — we never store your password in plain text
    
    While we take strong measures to protect your information, no method of electronic storage is 100% secure. We cannot guarantee absolute security.
    
    
    4. DATA SHARING — WE DO NOT SELL YOUR DATA
    
    We do NOT sell, rent, trade, or share your personal or health information with third parties for their commercial purposes.
    
    Limited exceptions:
    • Service providers (e.g., Supabase for backend hosting) who process data on our behalf under strict confidentiality obligations
    • If required by law, subpoena, or court order
    • To protect the rights, safety, or property of the App or its users
    
    
    5. YOUR RIGHTS AND CHOICES
    
    You have the right to:
    
    • Access all data you have logged in the App at any time
    • Edit or delete any individual entry (symptoms, medications, notes)
    • Delete your entire account, which will permanently remove all your data from our servers within 30 days
    • Export your data upon request by contacting us
    • Withdraw consent to this policy by discontinuing use and deleting your account
    
    
    6. HEALTH INFORMATION — IMPORTANT DISCLAIMERS
    
    Restart Trendy Headaches is a self-tracking tool, NOT a medical device or medical service.
    
    • The App does not provide medical advice, diagnosis, or treatment
    • Always consult a qualified healthcare provider regarding your symptoms and medications
    • The App is not intended for use in medical emergencies — if you are experiencing a medical emergency, contact emergency services immediately
    • We are not a HIPAA-covered entity, and information logged in the App is not protected by HIPAA
    
    
    7. AGE REQUIREMENT
    
    You must be at least 13 years old to create an account. If you are under 18, you should have a parent or legal guardian review this policy with you.
    
    
    8. CHANGES TO THIS POLICY
    
    We may update this Data Policy from time to time. Material changes will be communicated via in-app notification, and continued use of the App after such changes constitutes acceptance of the updated policy.
    
    
    9. CONTACT US
    
    If you have questions, concerns, or requests regarding your data, please contact us at:
    
    support@restarttrendyheadaches.com
    
    
    By tapping "I Agree" and creating an account, you confirm that you have read, understood, and agree to be bound by this Data & Privacy Policy.
    """
    
    /// A short summary shown above the "I agree" checkbox on the signup screen
    static let shortSummary = """
    We collect only what you enter — headache logs, symptoms, and medications — to power the App's tracking features. Your data is encrypted, never sold, and only accessible to you. This app is a self-tracking tool, not medical advice.
    """
}

import SwiftUI

struct DataPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Data & Privacy Policy")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(AppColors.cream)
                            
                            Text("Last updated: \(DataPolicyContent.lastUpdated)")
                                .font(.system(size: 13))
                                .foregroundColor(AppColors.cream.opacity(0.6))
                        }
                        
                        // Full policy text
                        Text(DataPolicyContent.fullPolicy)
                            .font(.system(size: 14))
                            .foregroundColor(AppColors.cream.opacity(0.9))
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Spacer(minLength: 30)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("X") { dismiss() }
                        .foregroundColor(AppColors.cream)
                        .buttonStyle(.plain)
                        .padding(10)
                }
            }
        }
    }
}

#Preview {
    DataPolicyView()
        .environmentObject(ThemeManager())
}
