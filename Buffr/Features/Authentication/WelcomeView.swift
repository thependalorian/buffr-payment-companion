//
//  WelcomeView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Purpose: Standalone welcome screen with app introduction and onboarding
//  Location: Features/Authentication/WelcomeView.swift
//

import SwiftUI

struct WelcomeView: View {
    @State private var currentPage = 0
    @State private var showAuth = false
    @State private var isAnimating = false
    
    let onComplete: () -> Void
    
    let onboardingPages = [
        OnboardingPage(
            title: "Welcome to Buffr",
            subtitle: "Your Next Payment Companion",
            description: "Making financial services accessible, affordable, and enjoyable for everyone in Namibia and beyond.",
            image: "creditcard.fill",
            color: Color(red: 0.0, green: 0.7, blue: 0.85)
        ),
        OnboardingPage(
            title: "Send Money Instantly",
            subtitle: "P2P Transfers Made Easy",
            description: "Send money to friends and family instantly using phone numbers or Buffr IDs. No more waiting in lines.",
            image: "paperplane.fill",
            color: Color.green
        ),
        OnboardingPage(
            title: "Pay Bills Effortlessly",
            subtitle: "All Your Bills in One Place",
            description: "Pay electricity, water, internet, and other utility bills directly from your Buffr wallet.",
            image: "doc.text.fill",
            color: Color.orange
        ),
        OnboardingPage(
            title: "AI-Powered Insights",
            subtitle: "Smart Financial Management",
            description: "Get personalized spending insights, credit scoring, and financial recommendations powered by AI.",
            image: "brain.head.profile.fill",
            color: Color.purple
        ),
        OnboardingPage(
            title: "Secure & Reliable",
            subtitle: "Your Money is Safe",
            description: "Bank-grade security with end-to-end encryption, biometric authentication, and fraud protection.",
            image: "shield.checkered.fill",
            color: Color.red
        )
    ]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.0, green: 0.7, blue: 0.85),
                    Color(red: 0.0, green: 0.6, blue: 0.75)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        OnboardingPageView(
                            page: onboardingPages[index],
                            isAnimating: isAnimating
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.5), value: currentPage)
                
                // Bottom section
                VStack(spacing: 24) {
                    // Page indicators
                    HStack(spacing: 8) {
                        ForEach(0..<onboardingPages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? Color.white : Color.white.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .animation(.easeInOut(duration: 0.3), value: currentPage)
                        }
                    }
                    
                    // Action buttons
                    VStack(spacing: 16) {
                        // Get Started button
                        Button(action: {
                            showAuth = true
                        }) {
                            HStack {
                                Text("Get Started")
                                    .font(.system(size: 18, weight: .semibold))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        
                        // Skip button
                        Button(action: {
                            onComplete()
                        }) {
                            Text("Skip Introduction")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8)) {
                isAnimating = true
            }
        }
        .fullScreenCover(isPresented: $showAuth) {
            AuthView()
        }
    }
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let description: String
    let image: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let isAnimating: Bool
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: page.image)
                    .font(.system(size: 50, weight: .medium))
                    .foregroundColor(.white)
            }
            .scaleEffect(isAnimating ? 1.0 : 0.8)
            .animation(.easeInOut(duration: 0.8), value: isAnimating)
            
            // Content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .opacity(isAnimating ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.8).delay(0.2), value: isAnimating)
                
                Text(page.subtitle)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .opacity(isAnimating ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.8).delay(0.4), value: isAnimating)
                
                Text(page.description)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineLimit(4)
                    .padding(.horizontal, 40)
                    .opacity(isAnimating ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.8).delay(0.6), value: isAnimating)
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
    }
}

#Preview {
    WelcomeView {
        print("Welcome completed")
    }
}
