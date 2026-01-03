//
//  OnboardingView.swift
//  DF820
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var gameManager: GameManager
    @State private var currentPage = 0
    @State private var buttonAnimating = false
    @Binding var showOnboarding: Bool
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "bolt.fill",
            title: "Train Your Reflexes",
            description: "Train your focus and reflexes through progressively harder challenges."
        ),
        OnboardingPage(
            icon: "arrow.left.and.right",
            title: "Navigate & Survive",
            description: "Dodge obstacles, build smart sequences, and unlock new paths."
        ),
        OnboardingPage(
            icon: "theatermasks.fill",
            title: "Collect Masks",
            description: "Collect unique masks as proof of mastery."
        )
    ]
    
    var body: some View {
        ZStack {
            // Background
            backgroundView
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button(action: skipOnboarding) {
                        Text("Skip")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppColors.textSecondary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                    }
                }
                .padding(.top, 20)
                .padding(.trailing, 10)
                
                Spacer()
                
                // Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // Page indicators
                HStack(spacing: 10) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? AppColors.accentPrimary : AppColors.textMuted)
                            .frame(width: 10, height: 10)
                            .scaleEffect(currentPage == index ? 1.2 : 1.0)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 30)
                
                // Continue button
                Button(action: nextPage) {
                    HStack {
                        Text(currentPage == pages.count - 1 ? "Get Started" : "Continue")
                            .font(.system(size: 18, weight: .bold))
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundColor(AppColors.backgroundMain)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(AppColors.accentGradient)
                    .cornerRadius(16)
                    .shadow(color: AppColors.accentPrimary.opacity(0.4), radius: 12, x: 0, y: 6)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
                .scaleEffect(buttonAnimating ? 1.0 : 0.9)
                .opacity(buttonAnimating ? 1.0 : 0.0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                buttonAnimating = true
            }
        }
    }
    
    private var backgroundView: some View {
        ZStack {
            AppColors.mainGradient
                .ignoresSafeArea()
            
            // Decorative elements
            GeometryReader { geo in
                // Top glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [AppColors.accentPrimary.opacity(0.15), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)
                    .offset(x: -100, y: -150)
                    .blur(radius: 60)
                
                // Bottom glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [AppColors.highlightGold.opacity(0.1), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 150
                        )
                    )
                    .frame(width: 300, height: 300)
                    .offset(x: geo.size.width - 100, y: geo.size.height - 200)
                    .blur(radius: 40)
            }
        }
    }
    
    private func nextPage() {
        if currentPage < pages.count - 1 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                currentPage += 1
            }
        } else {
            completeOnboarding()
        }
    }
    
    private func skipOnboarding() {
        completeOnboarding()
    }
    
    private func completeOnboarding() {
        withAnimation(.easeInOut(duration: 0.3)) {
            gameManager.hasSeenOnboarding = true
            showOnboarding = false
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}

// MARK: - Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var isVisible = false
    
    var body: some View {
        VStack(spacing: 30) {
            // Icon with glow effect
            ZStack {
                // Outer glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [AppColors.accentPrimary.opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 30,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                
                // Inner circle
                Circle()
                    .fill(AppColors.backgroundLighter)
                    .frame(width: 120, height: 120)
                    .overlay(
                        Circle()
                            .stroke(AppColors.accentPrimary.opacity(0.5), lineWidth: 2)
                    )
                
                // Icon
                Image(systemName: page.icon)
                    .font(.system(size: 48, weight: .medium))
                    .foregroundColor(AppColors.accentPrimary)
                    .shadow(color: AppColors.accentPrimary.opacity(0.5), radius: 10)
            }
            .scaleEffect(isVisible ? 1.0 : 0.5)
            .opacity(isVisible ? 1.0 : 0.0)
            
            VStack(spacing: 16) {
                // Title
                Text(page.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .offset(y: isVisible ? 0 : 20)
                    .opacity(isVisible ? 1.0 : 0.0)
                
                // Description
                Text(page.description)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 40)
                    .offset(y: isVisible ? 0 : 20)
                    .opacity(isVisible ? 1.0 : 0.0)
            }
        }
        .padding(.bottom, 60)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                isVisible = true
            }
        }
        .onDisappear {
            isVisible = false
        }
    }
}

#Preview {
    OnboardingView(gameManager: GameManager.shared, showOnboarding: .constant(true))
}
