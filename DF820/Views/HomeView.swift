//
//  HomeView.swift
//  DF820
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var currentScreen: AppScreen
    @State private var isAnimating = false
    @State private var pulseAnimation = false
    @State private var selectedLevel: GameLevel?
    
    var body: some View {
        ZStack {
            // Background
            backgroundView
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 30) {
                    Spacer().frame(height: 40)
                    
                    // Hero section
                    heroSection
                    
                    // Main play button
                    playButton
                    
                    // Navigation buttons
                    navigationButtons
                    
                    // Progress summary
                    progressSummary
                    
                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                isAnimating = true
            }
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                pulseAnimation = true
            }
        }
    }
    
    // MARK: - Background
    private var backgroundView: some View {
        ZStack {
            AppColors.mainGradient
                .ignoresSafeArea()
            
            // Animated background elements
            GeometryReader { geo in
                // Top decorative glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [AppColors.highlightGold.opacity(0.15), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)
                    .offset(x: geo.size.width / 2 - 200, y: -100)
                    .scaleEffect(pulseAnimation ? 1.1 : 0.9)
                    .blur(radius: 60)
                
                // Side accent
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [AppColors.accentPrimary.opacity(0.1), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 150
                        )
                    )
                    .frame(width: 300, height: 300)
                    .offset(x: -80, y: geo.size.height * 0.6)
                    .blur(radius: 50)
                
                // Bottom glow
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [AppColors.accentPrimary.opacity(0.08), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 500, height: 200)
                    .offset(x: geo.size.width / 2 - 250, y: geo.size.height - 100)
                    .blur(radius: 40)
            }
            
            // Pattern overlay
            patternOverlay
        }
    }
    
    private var patternOverlay: some View {
        GeometryReader { geo in
            ForEach(0..<6, id: \.self) { i in
                let xOffset = CGFloat(i % 3) * (geo.size.width / 2) - 50
                let yOffset = CGFloat(i / 3) * 300 + 100
                
                Image(systemName: "diamond.fill")
                    .font(.system(size: 30))
                    .foregroundColor(AppColors.accentPrimary.opacity(0.03))
                    .rotationEffect(.degrees(45))
                    .offset(x: xOffset, y: yOffset)
            }
        }
    }
    
    // MARK: - Hero Section
    private var heroSection: some View {
        VStack(spacing: 20) {
            // Trickster icon
            ZStack {
                // Outer glow ring
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [AppColors.highlightGold.opacity(0.5), AppColors.accentPrimary.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 3
                    )
                    .frame(width: 130, height: 130)
                    .scaleEffect(pulseAnimation ? 1.05 : 0.95)
                
                // Inner circle
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.backgroundLighter, AppColors.backgroundMain],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 110, height: 110)
                    .shadow(color: AppColors.highlightGold.opacity(0.3), radius: 20)
                
                // Icon
                Image(systemName: "theatermasks.fill")
                    .font(.system(size: 50, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AppColors.highlightGold, AppColors.accentPrimary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: AppColors.highlightGold.opacity(0.5), radius: 10)
            }
            .scaleEffect(isAnimating ? 1.0 : 0.5)
            .opacity(isAnimating ? 1.0 : 0.0)
            
            // Tagline
            Text("Master the Art of Evasion")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.textPrimary)
                .opacity(isAnimating ? 1.0 : 0.0)
                .offset(y: isAnimating ? 0 : 20)
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: isAnimating)
    }
    
    // MARK: - Play Button
    private var playButton: some View {
        Button(action: { startQuickPlay() }) {
            HStack(spacing: 15) {
                Image(systemName: "play.fill")
                    .font(.system(size: 24, weight: .bold))
                
                Text("PLAY")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .tracking(2)
            }
            .foregroundColor(AppColors.backgroundMain)
            .frame(maxWidth: .infinity)
            .frame(height: 70)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(AppColors.accentGradient)
                    
                    // Shine effect
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.3), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .center
                            )
                        )
                }
            )
            .shadow(color: AppColors.accentPrimary.opacity(0.5), radius: 20, x: 0, y: 10)
            .scaleEffect(pulseAnimation ? 1.02 : 0.98)
        }
        .buttonStyle(ScaleButtonStyle())
        .opacity(isAnimating ? 1.0 : 0.0)
        .offset(y: isAnimating ? 0 : 30)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: isAnimating)
    }
    
    // MARK: - Navigation Buttons
    private var navigationButtons: some View {
        HStack(spacing: 16) {
            // Levels button
            NavigationButton(
                icon: "square.grid.2x2.fill",
                title: "Levels",
                color: AppColors.highlightGold
            ) {
                withAnimation(.spring(response: 0.4)) {
                    currentScreen = .levels
                }
            }
            
            // Stats button
            NavigationButton(
                icon: "chart.bar.fill",
                title: "Stats",
                color: AppColors.accentPrimary
            ) {
                withAnimation(.spring(response: 0.4)) {
                    currentScreen = .settings
                }
            }
        }
        .opacity(isAnimating ? 1.0 : 0.0)
        .offset(y: isAnimating ? 0 : 30)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: isAnimating)
    }
    
    // MARK: - Progress Summary
    private var progressSummary: some View {
        VStack(spacing: 16) {
            // Masks collected
            HStack {
                HStack(spacing: 12) {
                    Image(systemName: "theatermasks.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppColors.highlightGold)
                    
                    Text("Masks Collected")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Spacer()
                
                Text("\(gameManager.unlockedMasksCount) / \(gameManager.totalMasksCount)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.highlightGold)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppColors.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(AppColors.highlightGold.opacity(0.2), lineWidth: 1)
                    )
            )
            
            // View rewards button
            Button(action: { currentScreen = .rewards }) {
                HStack {
                    Text("View Collection")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColors.accentPrimary)
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppColors.accentPrimary.opacity(0.7))
                }
            }
        }
        .opacity(isAnimating ? 1.0 : 0.0)
        .offset(y: isAnimating ? 0 : 30)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.4), value: isAnimating)
    }
    
    // MARK: - Actions
    private func startQuickPlay() {
        // Find first unlocked incomplete level, or first unlocked level
        if let level = gameManager.levels.first(where: { $0.isUnlocked && !$0.isCompleted }) {
            selectedLevel = level
            currentScreen = .game(level)
        } else if let level = gameManager.levels.first(where: { $0.isUnlocked }) {
            selectedLevel = level
            currentScreen = .game(level)
        }
    }
}

// MARK: - Navigation Button
struct NavigationButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AppColors.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
            )
            .shadow(color: color.opacity(0.2), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Scale Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    HomeView(gameManager: GameManager.shared, currentScreen: .constant(.home))
}

