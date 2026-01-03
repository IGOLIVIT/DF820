//
//  ContentView.swift
//  DF820
//

import SwiftUI

// MARK: - App Screen Enum
enum AppScreen: Equatable {
    case onboarding
    case home
    case levels
    case game(GameLevel)
    case rewards
    case settings
    
    static func == (lhs: AppScreen, rhs: AppScreen) -> Bool {
        switch (lhs, rhs) {
        case (.onboarding, .onboarding): return true
        case (.home, .home): return true
        case (.levels, .levels): return true
        case (.game(let l1), .game(let l2)): return l1.id == l2.id
        case (.rewards, .rewards): return true
        case (.settings, .settings): return true
        default: return false
        }
    }
}

// MARK: - Content View
struct ContentView: View {
    @StateObject private var gameManager = GameManager.shared
    @State private var currentScreen: AppScreen = .home
    @State private var showOnboarding: Bool = false
    @State private var gameViewId: UUID = UUID()
    
    var body: some View {
        ZStack {
            // Main content based on current screen
            Group {
                switch currentScreen {
                case .onboarding:
                    OnboardingView(gameManager: gameManager, showOnboarding: $showOnboarding)
                        .transition(.opacity)
                    
                case .home:
                    HomeView(gameManager: gameManager, currentScreen: $currentScreen)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                    
                case .levels:
                    LevelsView(gameManager: gameManager, currentScreen: $currentScreen)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                    
                case .game(let level):
                    GameView(gameManager: gameManager, currentScreen: $currentScreen, level: level)
                        .id(level.id) // Force recreation when level changes
                        .transition(.opacity)
                    
                case .rewards:
                    RewardsView(gameManager: gameManager, currentScreen: $currentScreen)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                    
                case .settings:
                    SettingsView(gameManager: gameManager, currentScreen: $currentScreen)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: currentScreen)
            
            // Onboarding overlay
            if showOnboarding {
                OnboardingView(gameManager: gameManager, showOnboarding: $showOnboarding)
                    .transition(.opacity)
                    .zIndex(100)
            }
        }
        .onAppear {
            checkOnboarding()
        }
        .onChange(of: showOnboarding) { newValue in
            if !newValue {
                withAnimation(.spring(response: 0.4)) {
                    currentScreen = .home
                }
            }
        }
    }
    
    private func checkOnboarding() {
        if !gameManager.hasSeenOnboarding {
            showOnboarding = true
            currentScreen = .onboarding
        }
    }
}

#Preview {
    ContentView()
}
