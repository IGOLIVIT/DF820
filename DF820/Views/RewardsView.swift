//
//  RewardsView.swift
//  DF820
//

import SwiftUI

struct RewardsView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var currentScreen: AppScreen
    @State private var isAnimating = false
    @State private var selectedMask: Mask?
    
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        ZStack {
            // Background
            backgroundView
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Stats summary
                statsSummary
                    .padding(.top, 16)
                
                // Masks grid
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(gameManager.masks) { mask in
                            MaskCard(mask: mask, isAnimating: isAnimating) {
                                if mask.isUnlocked {
                                    selectedMask = mask
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            
            // Mask detail overlay
            if let mask = selectedMask {
                maskDetailOverlay(mask: mask)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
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
                // Gold glow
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
                    .offset(x: geo.size.width - 200, y: 100)
                    .blur(radius: 60)
                
                // Purple accent
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "9B59B6").opacity(0.1), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 150
                        )
                    )
                    .frame(width: 300, height: 300)
                    .offset(x: -100, y: geo.size.height - 300)
                    .blur(radius: 50)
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
            
            Text("Collection")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.textPrimary)
            
            Spacer()
            
            Color.clear
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    // MARK: - Stats Summary
    private var statsSummary: some View {
        HStack(spacing: 20) {
            VStack(spacing: 4) {
                Text("\(gameManager.unlockedMasksCount)")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(AppColors.accentPrimary)
                
                Text("Unlocked")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppColors.textMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppColors.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(AppColors.accentPrimary.opacity(0.2), lineWidth: 1)
                    )
            )
            
            VStack(spacing: 4) {
                Text("\(gameManager.totalMasksCount - gameManager.unlockedMasksCount)")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(AppColors.textMuted)
                
                Text("Locked")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppColors.textMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppColors.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(AppColors.textMuted.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Mask Detail Overlay
    private func maskDetailOverlay(mask: Mask) -> some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    selectedMask = nil
                }
            
            VStack(spacing: 24) {
                // Mask icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: mask.rarity.glowColor).opacity(0.3), Color.clear],
                                center: .center,
                                startRadius: 30,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)
                    
                    Circle()
                        .fill(AppColors.backgroundLighter)
                        .frame(width: 100, height: 100)
                        .overlay(
                            Circle()
                                .stroke(Color(hex: mask.rarity.glowColor), lineWidth: 2)
                        )
                    
                    Image(systemName: "theatermasks.fill")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundColor(Color(hex: mask.rarity.glowColor))
                }
                
                // Mask info
                VStack(spacing: 12) {
                    Text(mask.name)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text(mask.rarity.rawValue)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: mask.rarity.glowColor))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color(hex: mask.rarity.glowColor).opacity(0.15))
                        )
                    
                    Text(mask.description)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
                
                // Close button
                Button(action: { selectedMask = nil }) {
                    Text("Close")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.accentPrimary)
                        .frame(width: 140, height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(AppColors.accentPrimary, lineWidth: 2)
                        )
                }
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(AppColors.backgroundMain)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color(hex: mask.rarity.glowColor).opacity(0.3), lineWidth: 1)
                    )
            )
            .shadow(color: Color(hex: mask.rarity.glowColor).opacity(0.3), radius: 30)
        }
    }
}

// MARK: - Mask Card
struct MaskCard: View {
    let mask: Mask
    let isAnimating: Bool
    let action: () -> Void
    
    private var glowColor: Color {
        Color(hex: mask.rarity.glowColor)
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                // Icon
                ZStack {
                    if mask.isUnlocked {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [glowColor.opacity(0.3), Color.clear],
                                    center: .center,
                                    startRadius: 10,
                                    endRadius: 40
                                )
                            )
                            .frame(width: 80, height: 80)
                    }
                    
                    Circle()
                        .fill(mask.isUnlocked ? AppColors.backgroundLighter : AppColors.backgroundMain.opacity(0.5))
                        .frame(width: 60, height: 60)
                        .overlay(
                            Circle()
                                .stroke(
                                    mask.isUnlocked ? glowColor.opacity(0.5) : AppColors.textMuted.opacity(0.2),
                                    lineWidth: 1
                                )
                        )
                    
                    if mask.isUnlocked {
                        Image(systemName: "theatermasks.fill")
                            .font(.system(size: 26))
                            .foregroundColor(glowColor)
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 22))
                            .foregroundColor(AppColors.textMuted.opacity(0.5))
                    }
                }
                
                // Name
                Text(mask.name)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(mask.isUnlocked ? AppColors.textPrimary : AppColors.textMuted)
                    .lineLimit(1)
                
                // Rarity
                Text(mask.rarity.rawValue)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(mask.isUnlocked ? glowColor : AppColors.textMuted.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AppColors.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                mask.isUnlocked ? glowColor.opacity(0.3) : AppColors.textMuted.opacity(0.1),
                                lineWidth: 1
                            )
                    )
            )
            .opacity(mask.isUnlocked ? 1.0 : 0.6)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!mask.isUnlocked)
        .opacity(isAnimating ? 1.0 : 0.0)
        .offset(y: isAnimating ? 0 : 20)
    }
}

#Preview {
    RewardsView(gameManager: GameManager.shared, currentScreen: .constant(.rewards))
}

