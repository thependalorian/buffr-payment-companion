//
//  SplashScreenView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Purpose: App launch screen with Buffr logo and initial setup
//  Location: Features/Authentication/SplashScreenView.swift
//

import SwiftUI

struct SplashScreenView: View {
    @State private var isAnimating = false
    @State private var showWelcome = false
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0.0
    
    let onComplete: () -> Void
    
    var body: some View {
        ZStack {
            // Background gradient matching PRP design
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.0, green: 0.7, blue: 0.85), // Buffr primary
                    Color(red: 0.0, green: 0.6, blue: 0.75)  // Buffr primary dark
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Spacer()
                
                // Buffr Logo with animation
                Image("BuffrLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 120, height: 120)
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                    .animation(.easeInOut(duration: 1.0), value: logoScale)
                    .animation(.easeInOut(duration: 1.0), value: logoOpacity)
                
                // App Title
                VStack(spacing: 8) {
                    Text("Buffr")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(logoOpacity)
                        .animation(.easeInOut(duration: 1.0).delay(0.3), value: logoOpacity)
                    
                    Text("Your Next Payment Companion")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .opacity(logoOpacity)
                        .animation(.easeInOut(duration: 1.0).delay(0.5), value: logoOpacity)
                }
                
                Spacer()
                
                // Loading indicator
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.2)
                        .opacity(logoOpacity)
                        .animation(.easeInOut(duration: 1.0).delay(0.7), value: logoOpacity)
                    
                    Text("Loading...")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                        .opacity(logoOpacity)
                        .animation(.easeInOut(duration: 1.0).delay(0.9), value: logoOpacity)
                }
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            startAnimation()
        }
        .fullScreenCover(isPresented: $showWelcome) {
            WelcomeView(onComplete: onComplete)
        }
    }
    
    private func startAnimation() {
        // Start logo animation
        withAnimation(.easeInOut(duration: 1.0)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        
        // Show welcome screen after animation completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            showWelcome = true
        }
    }
}

struct WelcomeView: View {
    @State private var isAnimating = false
    @State private var showLanguageSelection = false
    
    let onComplete: () -> Void
    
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
            
            VStack(spacing: 40) {
                Spacer()
                
                // App Logo
                Image("BuffrLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100, height: 100)
                    .scaleEffect(isAnimating ? 1.0 : 0.8)
                    .animation(.easeInOut(duration: 0.8), value: isAnimating)
                
                // Welcome Content
                VStack(spacing: 16) {
                    Text("Welcome to Buffr")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(isAnimating ? 1.0 : 0.0)
                        .animation(.easeInOut(duration: 0.8).delay(0.2), value: isAnimating)
                    
                    Text("Making financial services accessible, affordable, and enjoyable")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .opacity(isAnimating ? 1.0 : 0.0)
                        .animation(.easeInOut(duration: 0.8).delay(0.4), value: isAnimating)
                }
                
                Spacer()
                
                // Get Started Button
                Button(action: {
                    showLanguageSelection = true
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
                    .padding(.horizontal, 32)
                }
                .opacity(isAnimating ? 1.0 : 0.0)
                .animation(.easeInOut(duration: 0.8).delay(0.6), value: isAnimating)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            withAnimation {
                isAnimating = true
            }
        }
        .fullScreenCover(isPresented: $showLanguageSelection) {
            LanguageSelectionView()
        }
    }
}

#Preview {
    SplashScreenView {
        print("Splash completed")
    }
}
