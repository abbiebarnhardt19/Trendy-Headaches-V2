//
//  AppState.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var showResetPassword: Bool = false
    @Published var resetSessionReady: Bool = false
    @Published var emailConfirmed: Bool = false  // NEW
    @Published var resetCompleted: Bool = false  // NEW
    @Published var needsOnboarding: Bool = false
    @Published var showPostConfirmationOnboarding: Bool = false
    @Published var isLoggedIn: Bool = false 
}
