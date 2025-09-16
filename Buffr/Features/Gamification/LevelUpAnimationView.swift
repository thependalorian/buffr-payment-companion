//
//  LevelUpAnimationView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

// MARK: - Level Up Animation View
struct LevelUpAnimationView: View {
    @Binding var show: Bool
    let newLevel: Int
    let bonusPoints: Int
    
    // Animation states
    @State private var badgeScale: CGFloat = 0.5
    @State private var badgeGlow: Double = 0.0
    @State private var badgeOpacity: Double = 0.0
    @State private var backgroundOpacity: Double = 0.0
    @State private var confettiExploded: Bool = false
    @State private var textOpacity: Double = 0.0
    @State private var bonusTextScale: CGFloat = 0.8
    @State private var sparkleRotation: Double = 0.0
    
    var body: some View {
        ZStack {
            // Dim background
            if show {
                Color.black
                    .opacity(backgroundOpacity)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
            
            if show {
                VStack(spacing: .buffrSpacingL) {
                    ZStack {
                        // Outer glow ring
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [Color.buffrPrimary.opacity(0.8), Color.buffrSecondary.opacity(0.4)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 4
                            )
                            .frame(width: 140, height: 140)
                            .scaleEffect(badgeScale * 1.2)
                            .opacity(badgeGlow)
                        
                        // Badge circle with gradient
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.buffrPrimary, Color.buffrSecondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                            .scaleEffect(badgeScale)
                            .shadow(
                                color: Color.buffrPrimary.opacity(0.6 * badgeGlow),
                                radius: 20 * badgeGlow,
                                x: 0,
                                y: 0
                            )
                        
                        // Sparkle effects
                        ForEach(0..<8) { index in
                            sparkleView(at: index)
                        }
                        
                        // Level number
                        Text("\(newLevel)")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .scaleEffect(badgeScale)
                            .opacity(badgeOpacity)
                    }
                    
                    // Congratulations text
                    VStack(spacing: .buffrSpacingS) {
                        Text("Level Up!")
                            .font(.buffrTitle1)
                            .foregroundColor(.buffrText)
                            .opacity(textOpacity)
                        
                        Text("Congratulations!")
                            .font(.buffrHeadline)
                            .foregroundColor(.buffrTextSecondary)
                            .opacity(textOpacity)
                        
                        // Bonus points
                        HStack(spacing: .buffrSpacingXS) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.buffrWarning)
                                .font(.title3)
                            
                            Text("+\(bonusPoints) Bonus Points")
                                .font(.buffrBody)
                                .foregroundColor(.buffrWarning)
                        }
                        .padding(.buffrSpacingS)
                        .background(Color.buffrWarning.opacity(0.1))
                        .cornerRadius(8)
                        .scaleEffect(bonusTextScale)
                        .opacity(textOpacity)
                    }
                }
                .transition(.scale.combined(with: .opacity))
                .onAppear {
                    runAnimationSequence()
                }
            }
            
            // Confetti overlay
            if show && confettiExploded {
                ConfettiView()
                    .transition(.opacity)
            }
        }
    }
    
    // MARK: - Sparkle View
    private func sparkleView(at index: Int) -> some View {
        let angle = Double(index) * 45.0
        let radius: CGFloat = 80
        
        return Image(systemName: "sparkle")
            .font(.title2)
            .foregroundColor(.buffrWarning)
            .opacity(badgeGlow)
            .rotationEffect(.degrees(sparkleRotation + angle))
            .offset(
                x: cos(angle * .pi / 180) * radius,
                y: sin(angle * .pi / 180) * radius
            )
            .scaleEffect(badgeScale)
    }
    
    // MARK: - Animation Sequence
    private func runAnimationSequence() {
        // Stage 1: Fade in background
        withAnimation(.easeIn(duration: 0.3)) {
            backgroundOpacity = 0.7
        }
        
        // Stage 2: Badge scales up and fades in
        withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.3)) {
            badgeScale = 1.0
            badgeOpacity = 1.0
        }
        
        // Stage 3: Text appears
        withAnimation(.easeIn(duration: 0.4).delay(0.6)) {
            textOpacity = 1.0
        }
        
        // Stage 4: Bonus text scales up
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.8)) {
            bonusTextScale = 1.0
        }
        
        // Stage 5: Glow effect and sparkles
        withAnimation(.easeInOut(duration: 0.6).repeatCount(3, autoreverses: true).delay(1.0)) {
            badgeGlow = 1.0
        }
        
        // Stage 6: Sparkle rotation
        withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false).delay(1.2)) {
            sparkleRotation = 360.0
        }
        
        // Stage 7: Confetti burst
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeIn(duration: 0.4)) {
                confettiExploded = true
            }
        }
        
        // Auto-dismiss
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            dismissAnimation()
        }
    }
    
    private func dismissAnimation() {
        withAnimation(.easeOut(duration: 0.4)) {
            backgroundOpacity = 0.0
            badgeOpacity = 0.0
            textOpacity = 0.0
            badgeGlow = 0.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            show = false
            resetStates()
        }
    }
    
    private func resetStates() {
        badgeScale = 0.5
        badgeGlow = 0.0
        badgeOpacity = 0.0
        backgroundOpacity = 0.0
        confettiExploded = false
        textOpacity = 0.0
        bonusTextScale = 0.8
        sparkleRotation = 0.0
    }
}

// MARK: - Confetti View
struct ConfettiView: View {
    @State private var confettis = (0..<50).map { _ in ConfettiPiece.random() }
    
    var body: some View {
        GeometryReader { geometry in
            ForEach(confettis) { confetti in
                confettiShape(for: confetti)
                    .fill(confetti.color)
                    .frame(width: confetti.size, height: confetti.size * 0.6)
                    .rotationEffect(.degrees(confetti.rotation))
                    .position(
                        x: confetti.x * geometry.size.width,
                        y: confetti.y * geometry.size.height
                    )
                    .opacity(confetti.opacity)
                    .animation(
                        .linear(duration: confetti.duration)
                        .delay(confetti.delay),
                        value: confetti.y
                    )
            }
        }
    }
    
    @ViewBuilder
    private func confettiShape(for confetti: ConfettiPiece) -> some Shape {
        switch confetti.shape {
        case .rectangle:
            Rectangle()
        case .circle:
            Circle()
        case .triangle:
            Triangle()
        case .star:
            Star()
        }
    }
}

// MARK: - Confetti Piece
struct ConfettiPiece: Identifiable {
    let id = UUID()
    var x: Double
    var y: Double
    var size: CGFloat
    var rotation: Double
    var color: Color
    var opacity: Double
    var duration: Double
    var delay: Double
    var shape: ConfettiShape
    
    enum ConfettiShape {
        case rectangle, circle, triangle, star
    }
    
    static func random() -> ConfettiPiece {
        let colors: [Color] = [
            .buffrPrimary, .buffrSecondary, .buffrWarning, .buffrSuccess,
            .buffrAccent, Color.orange, Color.pink, Color.purple
        ]
        
        return ConfettiPiece(
            x: Double.random(in: 0...1),
            y: -0.1, // Start above screen
            size: CGFloat.random(in: 8...16),
            rotation: Double.random(in: 0...360),
            color: colors.randomElement() ?? .buffrPrimary,
            opacity: Double.random(in: 0.7...1.0),
            duration: Double.random(in: 2.0...4.0),
            delay: Double.random(in: 0...0.8),
            shape: [.rectangle, .circle, .triangle, .star].randomElement() ?? .rectangle
        )
    }
}

// MARK: - Custom Shapes
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct Star: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        for i in 0..<10 {
            let angle = Double(i) * .pi / 5
            let r = i % 2 == 0 ? radius : radius * 0.4
            let x = center.x + CGFloat(cos(angle)) * r
            let y = center.y + CGFloat(sin(angle)) * r
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Badge Unlock Animation
struct BadgeUnlockAnimationView: View {
    @Binding var show: Bool
    let badge: Badge
    
    @State private var badgeScale: CGFloat = 0.3
    @State private var badgeOpacity: Double = 0.0
    @State private var backgroundOpacity: Double = 0.0
    @State private var textOpacity: Double = 0.0
    @State private var glowIntensity: Double = 0.0
    
    var body: some View {
        ZStack {
            if show {
                Color.black
                    .opacity(backgroundOpacity)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
            
            if show {
                VStack(spacing: .buffrSpacingL) {
                    ZStack {
                        // Glow effect
                        Circle()
                            .fill(Color.buffrWarning.opacity(0.3))
                            .frame(width: 100, height: 100)
                            .blur(radius: 20)
                            .scaleEffect(glowIntensity)
                        
                        // Badge background
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.buffrWarning, Color.buffrWarning.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 80, height: 80)
                            .scaleEffect(badgeScale)
                            .shadow(color: .buffrWarning.opacity(0.5), radius: 10, x: 0, y: 0)
                        
                        // Badge icon
                        Image(systemName: badge.icon)
                            .font(.title)
                            .foregroundColor(.white)
                            .scaleEffect(badgeScale)
                            .opacity(badgeOpacity)
                    }
                    
                    VStack(spacing: .buffrSpacingS) {
                        Text("Badge Unlocked!")
                            .font(.buffrTitle2)
                            .foregroundColor(.buffrText)
                            .opacity(textOpacity)
                        
                        Text(badge.title)
                            .font(.buffrHeadline)
                            .foregroundColor(.buffrPrimary)
                            .opacity(textOpacity)
                        
                        Text(badge.description)
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                            .multilineTextAlignment(.center)
                            .opacity(textOpacity)
                    }
                }
                .transition(.scale.combined(with: .opacity))
                .onAppear {
                    runBadgeAnimation()
                }
            }
        }
    }
    
    private func runBadgeAnimation() {
        withAnimation(.easeIn(duration: 0.3)) {
            backgroundOpacity = 0.6
        }
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.2)) {
            badgeScale = 1.0
            badgeOpacity = 1.0
        }
        
        withAnimation(.easeIn(duration: 0.4).delay(0.4)) {
            textOpacity = 1.0
        }
        
        withAnimation(.easeInOut(duration: 0.8).repeatCount(2, autoreverses: true).delay(0.6)) {
            glowIntensity = 1.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            dismissBadgeAnimation()
        }
    }
    
    private func dismissBadgeAnimation() {
        withAnimation(.easeOut(duration: 0.3)) {
            backgroundOpacity = 0.0
            badgeOpacity = 0.0
            textOpacity = 0.0
            glowIntensity = 0.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            show = false
            resetBadgeStates()
        }
    }
    
    private func resetBadgeStates() {
        badgeScale = 0.3
        badgeOpacity = 0.0
        backgroundOpacity = 0.0
        textOpacity = 0.0
        glowIntensity = 0.0
    }
}

// MARK: - Preview
struct LevelUpAnimationView_Previews: PreviewProvider {
    @State static var show = true
    static var previews: some View {
        ZStack {
            Color.buffrBackground.edgesIgnoringSafeArea(.all)
            LevelUpAnimationView(show: $show, newLevel: 5, bonusPoints: 250)
        }
    }
}

struct BadgeUnlockAnimationView_Previews: PreviewProvider {
    @State static var show = true
    static var previews: some View {
        ZStack {
            Color.buffrBackground.edgesIgnoringSafeArea(.all)
            BadgeUnlockAnimationView(
                show: $show,
                badge: Badge(
                    id: UUID(),
                    title: "Saver",
                    description: "Save 1,000 points",
                    icon: "banknote.fill",
                    isUnlocked: true,
                    unlockedAt: Date(),
                    category: .financial
                )
            )
        }
    }
}
