//
//  LandingPageView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//

import SwiftUI

struct LandingPageView: View {
    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ZStack {
                    LandingPageBackground()
                    
                    // --- CENTER CONTENT ---
                    VStack(spacing: 18) {
                        Spacer()
                        
                        AppTitleText(text: "Trendy\nHeadaches")
                        
                        StyledNavigationButton(title: "Sign In",  destination: LoginView())
                        
                        StyledNavigationButton( title: "Sign Up", destination: CreateAccountView())
                        
                        Spacer()
                    }
                }
            }
            .ignoresSafeArea()
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    LandingPageView()
}
