//
//  LevelsView.swift
//  DF820
//

import SwiftUI

struct LevelsView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var currentScreen: AppScreen
    @State private var selectedDifficulty: Difficulty = .easy
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Background
            backgroundView
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Difficulty selector
                difficultySelector
                    .padding(.top, 20)
                
                // Levels grid
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 16) {
                        ForEach(gameManager.levels(for: selectedDifficulty)) { level in
                            LevelCard(level: level) {
                                if level.isUnlocked {
                                    withAnimation(.spring(response: 0.4)) {
                                        currentScreen = .game(level)
                                    }
                                }
                            }
                            .opacity(isAnimating ? 1.0 : 0.0)
                            .offset(y: isAnimating ? 0 : 20)
                            .animation(
                                .spring(response: 0.5, dampingFraction: 0.8)
                                .delay(Double(level.levelNumber) * 0.05),
                                value: isAnimating
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            selectedDifficulty = gameManager.currentDifficulty
            withAnimation(.easeOut(duration: 0.5)) {
                isAnimating = true
            }
        }
        .onChange(of: selectedDifficulty) { newValue in
            gameManager.currentDifficulty = newValue
            isAnimating = false
            withAnimation(.easeOut(duration: 0.3)) {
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
                            colors: [difficultyColor.opacity(0.15), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)
                    .offset(x: geo.size.width - 200, y: -100)
                    .blur(radius: 60)
                    .animation(.easeInOut(duration: 0.5), value: selectedDifficulty)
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
            
            Text("Select Stage")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.textPrimary)
            
            Spacer()
            
            // Placeholder for symmetry
            Color.clear
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    // MARK: - Difficulty Selector
    private var difficultySelector: some View {
        HStack(spacing: 12) {
            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                DifficultyTab(
                    difficulty: difficulty,
                    isSelected: selectedDifficulty == difficulty,
                    completedCount: gameManager.levels(for: difficulty).filter { $0.isCompleted }.count,
                    totalCount: difficulty.levelCount
                ) {
                    withAnimation(.spring(response: 0.3)) {
                        selectedDifficulty = difficulty
                    }
                }
            }
        }
        .padding(.horizontal, 24)
    }
    
    private var difficultyColor: Color {
        switch selectedDifficulty {
        case .easy: return AppColors.accentPrimary
        case .normal: return AppColors.highlightGold
        case .hard: return Color(hex: "FF4757")
        }
    }
}

// MARK: - Difficulty Tab
struct DifficultyTab: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let completedCount: Int
    let totalCount: Int
    let action: () -> Void
    
    private var tabColor: Color {
        switch difficulty {
        case .easy: return AppColors.accentPrimary
        case .normal: return AppColors.highlightGold
        case .hard: return Color(hex: "FF4757")
        }
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(difficulty.rawValue)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(isSelected ? tabColor : AppColors.textMuted)
                
                Text("\(completedCount)/\(totalCount)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(isSelected ? tabColor.opacity(0.8) : AppColors.textMuted.opacity(0.6))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? tabColor.opacity(0.15) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? tabColor.opacity(0.5) : AppColors.textMuted.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Level Card
struct LevelCard: View {
    let level: GameLevel
    let action: () -> Void
    
    private var statusColor: Color {
        if level.isCompleted {
            return AppColors.accentPrimary
        } else if level.isUnlocked {
            return AppColors.highlightGold
        } else {
            return AppColors.textMuted
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Level number / lock icon
                ZStack {
                    Circle()
                        .fill(statusColor.opacity(0.15))
                        .frame(width: 56, height: 56)
                    
                    if level.isUnlocked {
                        if level.isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(statusColor)
                        } else {
                            Text("\(level.levelNumber)")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(statusColor)
                        }
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(statusColor)
                    }
                }
                
                // Level info
                VStack(alignment: .leading, spacing: 6) {
                    Text(level.title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(level.isUnlocked ? AppColors.textPrimary : AppColors.textMuted)
                    
                    Text(level.description)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(level.isUnlocked ? AppColors.textSecondary : AppColors.textMuted.opacity(0.6))
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Start button or best score
                if level.isUnlocked {
                    if level.isCompleted && level.bestScore > 0 {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Best")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(AppColors.textMuted)
                            
                            Text("\(level.bestScore)")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(AppColors.accentPrimary)
                        }
                    }
                    
                    Image(systemName: "play.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AppColors.backgroundMain)
                        .frame(width: 40, height: 40)
                        .background(
                            Circle()
                                .fill(statusColor)
                        )
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AppColors.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(statusColor.opacity(level.isUnlocked ? 0.3 : 0.1), lineWidth: 1)
                    )
            )
            .opacity(level.isUnlocked ? 1.0 : 0.6)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!level.isUnlocked)
    }
}

#Preview {
    LevelsView(gameManager: GameManager.shared, currentScreen: .constant(.levels))
}

