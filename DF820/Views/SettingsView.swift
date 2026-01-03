//
//  SettingsView.swift
//  DF820
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var currentScreen: AppScreen
    @State private var isAnimating = false
    @State private var showResetConfirmation = false
    
    var body: some View {
        ZStack {
            // Background
            backgroundView
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Statistics section
                        statisticsSection
                        
                        // Reset section
                        resetSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 40)
                }
            }
            
            // Reset confirmation
            if showResetConfirmation {
                resetConfirmationOverlay
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                isAnimating = true
            }
        }
    }
    
    // MARK: - Background
    private var backgroundView: some View {
        ZStack {
            AppColors.mainGradient
                .ignoresSafeArea()
            
            // Decorative elements
            GeometryReader { geo in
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
                    .offset(x: -80, y: 100)
                    .blur(radius: 50)
                
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [AppColors.highlightGold.opacity(0.08), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .offset(x: geo.size.width - 100, y: geo.size.height - 200)
                    .blur(radius: 40)
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button(action: { currentScreen = .home }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(AppColors.backgroundLighter.opacity(0.5))
                    )
            }
            
            Spacer()
            
            Text("Statistics")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.textPrimary)
            
            Spacer()
            
            Color.clear
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    // MARK: - Statistics Section
    private var statisticsSection: some View {
        VStack(spacing: 16) {
            // Section header
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 18))
                    .foregroundColor(AppColors.accentPrimary)
                
                Text("Your Progress")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.textPrimary)
                
                Spacer()
            }
            
            // Stats cards
            VStack(spacing: 12) {
                StatCard(
                    icon: "checkmark.circle.fill",
                    title: "Levels Completed",
                    value: "\(gameManager.statistics.totalLevelsCompleted)",
                    color: AppColors.accentPrimary,
                    isAnimating: isAnimating,
                    delay: 0.1
                )
                
                StatCard(
                    icon: "flame.fill",
                    title: "Highest Difficulty",
                    value: gameManager.statistics.highestDifficulty,
                    color: difficultyColor(gameManager.statistics.highestDifficulty),
                    isAnimating: isAnimating,
                    delay: 0.2
                )
                
                StatCard(
                    icon: "clock.fill",
                    title: "Total Play Time",
                    value: gameManager.statistics.formattedPlayTime,
                    color: AppColors.highlightGold,
                    isAnimating: isAnimating,
                    delay: 0.3
                )
                
                StatCard(
                    icon: "theatermasks.fill",
                    title: "Masks Collected",
                    value: "\(gameManager.unlockedMasksCount) / \(gameManager.totalMasksCount)",
                    color: Color(hex: "9B59B6"),
                    isAnimating: isAnimating,
                    delay: 0.4
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(AppColors.cardGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(AppColors.accentPrimary.opacity(0.2), lineWidth: 1)
                )
        )
        .opacity(isAnimating ? 1.0 : 0.0)
        .offset(y: isAnimating ? 0 : 20)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isAnimating)
    }
    
    // MARK: - Reset Section
    private var resetSection: some View {
        VStack(spacing: 16) {
            // Warning text
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "FF4757"))
                
                Text("Danger Zone")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(hex: "FF4757"))
                
                Spacer()
            }
            
            // Reset button
            Button(action: { showResetConfirmation = true }) {
                HStack {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 16))
                    
                    Text("Reset Progress")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(Color(hex: "FF4757"))
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color(hex: "FF4757").opacity(0.5), lineWidth: 2)
                )
            }
            
            Text("This will erase all your progress, unlocked levels, and collected masks.")
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(AppColors.textMuted)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(AppColors.cardGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color(hex: "FF4757").opacity(0.2), lineWidth: 1)
                )
        )
        .opacity(isAnimating ? 1.0 : 0.0)
        .offset(y: isAnimating ? 0 : 20)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2), value: isAnimating)
    }
    
    // MARK: - Reset Confirmation Overlay
    private var resetConfirmationOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    showResetConfirmation = false
                }
            
            VStack(spacing: 24) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(Color(hex: "FF4757"))
                
                VStack(spacing: 8) {
                    Text("Reset All Progress?")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text("This action cannot be undone. All your levels, masks, and statistics will be erased.")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                
                VStack(spacing: 12) {
                    Button(action: {
                        gameManager.resetProgress()
                        showResetConfirmation = false
                    }) {
                        Text("Yes, Reset Everything")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(hex: "FF4757"))
                            )
                    }
                    
                    Button(action: { showResetConfirmation = false }) {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppColors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                    }
                }
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(AppColors.backgroundMain)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color(hex: "FF4757").opacity(0.3), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 30)
        }
    }
    
    // MARK: - Helper
    private func difficultyColor(_ difficulty: String) -> Color {
        switch difficulty {
        case "Easy": return AppColors.accentPrimary
        case "Normal": return AppColors.highlightGold
        case "Hard": return Color(hex: "FF4757")
        default: return AppColors.textMuted
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    let isAnimating: Bool
    let delay: Double
    
    var body: some View {
        HStack {
            // Icon
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(color)
            }
            
            // Title
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(AppColors.textSecondary)
            
            Spacer()
            
            // Value
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(AppColors.backgroundMain.opacity(0.5))
        )
        .opacity(isAnimating ? 1.0 : 0.0)
        .offset(x: isAnimating ? 0 : -20)
        .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(delay), value: isAnimating)
    }
}

#Preview {
    SettingsView(gameManager: GameManager.shared, currentScreen: .constant(.settings))
}

