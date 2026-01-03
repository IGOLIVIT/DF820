//
//  GameView.swift
//  DF820
//

import SwiftUI
import Combine

struct GameView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var currentScreen: AppScreen
    let level: GameLevel
    
    @State private var playerLane: Int = 1
    @State private var obstacles: [Obstacle] = []
    @State private var score: Int = 0
    @State private var isPlaying: Bool = false
    @State private var isPaused: Bool = false
    @State private var gameOver: Bool = false
    @State private var gameWon: Bool = false
    @State private var showStartAnimation: Bool = true
    @State private var countdown: Int = 3
    @State private var playerBounce: Bool = false
    @State private var hitFlash: Bool = false
    @State private var sessionStartTime: Date?
    @State private var gameId: UUID = UUID()
    
    // Timer references for proper cleanup
    @State private var countdownTimer: Timer?
    @State private var spawnTimer: Timer?
    
    // Game area dimensions stored for collision detection
    @State private var gameAreaHeight: CGFloat = 0
    @State private var topBarHeight: CGFloat = 70 // Approximate top bar height
    
    private let laneCount = 3
    private let gameTimer = Timer.publish(every: 1/60, on: .main, in: .common).autoconnect()
    
    // Player dimensions
    private let playerWidth: CGFloat = 50
    private let playerHeight: CGFloat = 60
    private let playerBottomOffset: CGFloat = 100 // Distance from bottom of game area
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                gameBackground(geometry: geometry)
                
                if showStartAnimation {
                    // Countdown
                    countdownView
                } else if gameOver || gameWon {
                    // Game over / win overlay
                    gameEndOverlay
                } else {
                    // Game content
                    VStack(spacing: 0) {
                        // Top bar
                        gameTopBar
                            .background(
                                GeometryReader { topBarGeo in
                                    Color.clear.onAppear {
                                        topBarHeight = topBarGeo.size.height
                                    }
                                }
                            )
                        
                        // Game area
                        gameArea(geometry: geometry)
                    }
                    
                    // Pause overlay
                    if isPaused {
                        pauseOverlay
                    }
                }
            }
        }
        .id(gameId) // Force view recreation when game restarts
        .onReceive(gameTimer) { _ in
            if isPlaying && !isPaused && !gameOver && !gameWon {
                updateGame()
            }
        }
        .onAppear {
            resetGameState()
            startCountdown()
        }
        .onDisappear {
            cleanupTimers()
            savePlayTime()
        }
    }
    
    // MARK: - Background
    private func gameBackground(geometry: GeometryProxy) -> some View {
        ZStack {
            AppColors.mainGradient
                .ignoresSafeArea()
            
            // Lane lines
            VStack {
                Spacer().frame(height: topBarHeight)
                
                HStack(spacing: 0) {
                    ForEach(0..<laneCount, id: \.self) { lane in
                        Rectangle()
                            .fill(Color.clear)
                            .frame(maxWidth: .infinity)
                            .overlay(
                                Rectangle()
                                    .fill(AppColors.accentPrimary.opacity(0.1))
                                    .frame(width: 2)
                                    .offset(x: lane == 0 ? geometry.size.width / CGFloat(laneCount) / 2 : 0),
                                alignment: .trailing
                            )
                    }
                }
                
                Spacer()
            }
            
            // Hit flash
            if hitFlash {
                Color.red.opacity(0.3)
                    .ignoresSafeArea()
                    .animation(.easeOut(duration: 0.2), value: hitFlash)
            }
        }
    }
    
    // MARK: - Countdown View
    private var countdownView: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text(level.title)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.textPrimary)
                
                Text(level.difficulty.rawValue)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(difficultyColor)
                
                Spacer().frame(height: 40)
                
                Text(countdown > 0 ? "\(countdown)" : "GO!")
                    .font(.system(size: 80, weight: .black, design: .rounded))
                    .foregroundColor(countdown > 0 ? AppColors.textPrimary : AppColors.accentPrimary)
                    .scaleEffect(countdown > 0 ? 1.0 : 1.3)
                    .animation(.spring(response: 0.3), value: countdown)
            }
        }
    }
    
    // MARK: - Top Bar
    private var gameTopBar: some View {
        HStack {
            // Pause button
            Button(action: { 
                isPaused = true 
            }) {
                Image(systemName: "pause.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(AppColors.backgroundLighter.opacity(0.6))
                    )
            }
            
            Spacer()
            
            // Score
            VStack(spacing: 2) {
                Text("SCORE")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(AppColors.textMuted)
                
                Text("\(score)")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(AppColors.accentPrimary)
            }
            
            Spacer()
            
            // Progress to win
            VStack(spacing: 2) {
                Text("GOAL")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(AppColors.textMuted)
                
                Text("\(level.requiredScore)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.highlightGold)
            }
            .frame(width: 50)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 10)
    }
    
    // MARK: - Game Area
    private func gameArea(geometry: GeometryProxy) -> some View {
        let laneWidth = geometry.size.width / CGFloat(laneCount)
        
        return GeometryReader { areaGeo in
            let areaHeight = areaGeo.size.height
            let playerY = areaHeight - playerBottomOffset
            
            ZStack {
                // Obstacles
                ForEach(obstacles) { obstacle in
                    ObstacleView(obstacle: obstacle)
                        .position(
                            x: CGFloat(obstacle.lane) * laneWidth + laneWidth / 2,
                            y: obstacle.yPosition
                        )
                }
                
                // Player
                PlayerView(bounce: playerBounce)
                    .position(
                        x: CGFloat(playerLane) * laneWidth + laneWidth / 2,
                        y: playerY
                    )
                
                // Touch areas for lane switching
                HStack(spacing: 0) {
                    ForEach(0..<laneCount, id: \.self) { lane in
                        Rectangle()
                            .fill(Color.clear)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                switchToLane(lane)
                            }
                    }
                }
            }
            .onAppear {
                gameAreaHeight = areaHeight
            }
            .onChange(of: areaGeo.size.height) { newHeight in
                gameAreaHeight = newHeight
            }
        }
    }
    
    // MARK: - Pause Overlay
    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("PAUSED")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(AppColors.textPrimary)
                
                VStack(spacing: 16) {
                    // Resume
                    Button(action: { isPaused = false }) {
                        HStack {
                            Image(systemName: "play.fill")
                                .font(.system(size: 18))
                            Text("Resume")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(AppColors.backgroundMain)
                        .frame(width: 200, height: 54)
                        .background(AppColors.accentGradient)
                        .cornerRadius(16)
                    }
                    
                    // Restart
                    Button(action: restartGame) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 18))
                            Text("Restart")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(AppColors.textPrimary)
                        .frame(width: 200, height: 54)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(AppColors.textMuted, lineWidth: 2)
                        )
                    }
                    
                    // Exit
                    Button(action: exitGame) {
                        HStack {
                            Image(systemName: "xmark")
                                .font(.system(size: 18))
                            Text("Exit")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(AppColors.textMuted)
                        .frame(width: 200, height: 54)
                    }
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(AppColors.backgroundMain)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(AppColors.accentPrimary.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Game End Overlay
    private var gameEndOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                if gameWon {
                    // Win state
                    Image(systemName: "theatermasks.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.highlightGold, AppColors.accentPrimary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: AppColors.highlightGold.opacity(0.5), radius: 20)
                    
                    Text("STAGE COMPLETE!")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(AppColors.accentPrimary)
                    
                    Text("New mask unlocked!")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AppColors.highlightGold)
                    
                } else {
                    // Lose state
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color(hex: "FF4757"))
                    
                    Text("OBSTACLE HIT")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: "FF4757"))
                    
                    Text("You collided with an obstacle")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                }
                
                // Score display
                VStack(spacing: 4) {
                    Text("Score")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppColors.textMuted)
                    
                    Text("\(score)")
                        .font(.system(size: 40, weight: .black, design: .rounded))
                        .foregroundColor(AppColors.textPrimary)
                }
                .padding(.vertical, 10)
                
                VStack(spacing: 16) {
                    // Next / Retry
                    Button(action: {
                        if gameWon {
                            nextLevel()
                        } else {
                            restartGame()
                        }
                    }) {
                        HStack {
                            Image(systemName: gameWon ? "arrow.right" : "arrow.clockwise")
                                .font(.system(size: 18))
                            Text(gameWon ? "Next Stage" : "Try Again")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(AppColors.backgroundMain)
                        .frame(width: 220, height: 54)
                        .background(AppColors.accentGradient)
                        .cornerRadius(16)
                    }
                    
                    // View Rewards (only on win)
                    if gameWon {
                        Button(action: { 
                            cleanupTimers()
                            currentScreen = .rewards 
                        }) {
                            HStack {
                                Image(systemName: "theatermasks.fill")
                                    .font(.system(size: 16))
                                Text("View Collection")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(AppColors.highlightGold)
                        }
                    }
                    
                    // Back to levels
                    Button(action: exitGame) {
                        Text("Back to Levels")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppColors.textMuted)
                    }
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(AppColors.backgroundMain)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                gameWon ? AppColors.accentPrimary.opacity(0.3) : Color(hex: "FF4757").opacity(0.3),
                                lineWidth: 1
                            )
                    )
            )
        }
    }
    
    // MARK: - Difficulty Color
    private var difficultyColor: Color {
        switch level.difficulty {
        case .easy: return AppColors.accentPrimary
        case .normal: return AppColors.highlightGold
        case .hard: return Color(hex: "FF4757")
        }
    }
    
    // MARK: - Game Logic
    private func resetGameState() {
        obstacles.removeAll()
        score = 0
        playerLane = 1
        isPlaying = false
        isPaused = false
        gameOver = false
        gameWon = false
        showStartAnimation = true
        countdown = 3
        playerBounce = false
        hitFlash = false
        sessionStartTime = Date()
    }
    
    private func cleanupTimers() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        spawnTimer?.invalidate()
        spawnTimer = nil
    }
    
    private func startCountdown() {
        cleanupTimers()
        sessionStartTime = Date()
        countdown = 3
        
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdown > 0 {
                countdown -= 1
            } else {
                timer.invalidate()
                countdownTimer = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showStartAnimation = false
                    isPlaying = true
                    startSpawning()
                }
            }
        }
    }
    
    private func startSpawning() {
        spawnTimer?.invalidate()
        spawnTimer = Timer.scheduledTimer(withTimeInterval: level.spawnInterval, repeats: true) { timer in
            if !isPlaying || isPaused || gameOver || gameWon {
                timer.invalidate()
                spawnTimer = nil
                return
            }
            spawnObstacle()
        }
    }
    
    private func spawnObstacle() {
        let randomLane = Int.random(in: 0..<laneCount)
        let types: [Obstacle.ObstacleType] = [.spike, .barrier, .moving]
        let randomType = types.randomElement() ?? .spike
        
        let obstacle = Obstacle(lane: randomLane, yPosition: -50, type: randomType)
        obstacles.append(obstacle)
    }
    
    private func updateGame() {
        guard isPlaying && !isPaused && !gameOver && !gameWon else { return }
        
        // Move obstacles
        for i in obstacles.indices.reversed() {
            obstacles[i].yPosition += CGFloat(level.obstacleSpeed)
            
            // Handle moving obstacles
            if obstacles[i].type == .moving {
                // Occasionally change lane
                if Int.random(in: 0...100) < 2 {
                    let newLane = (obstacles[i].lane + (Bool.random() ? 1 : -1) + laneCount) % laneCount
                    obstacles[i].lane = newLane
                }
            }
        }
        
        // Check collisions
        checkCollisions()
        
        // Don't continue if game ended
        guard !gameOver && !gameWon else { return }
        
        // Remove off-screen obstacles and add score
        // Use gameAreaHeight instead of screen height
        let maxY = gameAreaHeight + 50
        let previousCount = obstacles.count
        obstacles.removeAll { $0.yPosition > maxY }
        let removedCount = previousCount - obstacles.count
        if removedCount > 0 {
            score += removedCount
            triggerPlayerBounce()
            
            // Check win condition after scoring
            if score >= level.requiredScore {
                winGame()
            }
        }
    }
    
    private func checkCollisions() {
        guard gameAreaHeight > 0 else { return }
        
        // Player position within the game area (not screen)
        let playerY = gameAreaHeight - playerBottomOffset
        
        // Player hitbox (smaller than visual for fair gameplay)
        let hitboxReduction: CGFloat = 10
        let playerTop = playerY - (playerHeight / 2) + hitboxReduction
        let playerBottom = playerY + (playerHeight / 2) - hitboxReduction
        
        for obstacle in obstacles {
            if obstacle.lane == playerLane {
                // Obstacle hitbox
                let obstacleHitboxReduction: CGFloat = 5
                let obstacleBottom = obstacle.yPosition + (obstacle.type.height / 2) - obstacleHitboxReduction
                let obstacleTop = obstacle.yPosition - (obstacle.type.height / 2) + obstacleHitboxReduction
                
                // Check for overlap
                if obstacleBottom > playerTop && obstacleTop < playerBottom {
                    loseGame()
                    return
                }
            }
        }
    }
    
    private func switchToLane(_ lane: Int) {
        guard lane >= 0 && lane < laneCount else { return }
        guard isPlaying && !isPaused && !gameOver && !gameWon else { return }
        
        withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
            playerLane = lane
        }
    }
    
    private func triggerPlayerBounce() {
        playerBounce = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            playerBounce = false
        }
    }
    
    private func loseGame() {
        guard !gameOver && !gameWon else { return }
        
        isPlaying = false
        gameOver = true
        hitFlash = true
        cleanupTimers()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            hitFlash = false
        }
        
        savePlayTime()
    }
    
    private func winGame() {
        guard !gameOver && !gameWon else { return }
        
        isPlaying = false
        gameWon = true
        cleanupTimers()
        gameManager.completeLevel(level.id, score: score)
        savePlayTime()
    }
    
    private func restartGame() {
        cleanupTimers()
        gameId = UUID() // Force view recreation
        resetGameState()
        startCountdown()
    }
    
    private func nextLevel() {
        cleanupTimers()
        savePlayTime()
        
        // Find next level
        let currentLevelNumber = level.levelNumber
        let nextLevelId = "\(level.difficulty.rawValue)_\(currentLevelNumber + 1)"
        
        if let nextLevel = gameManager.levels.first(where: { $0.id == nextLevelId && $0.isUnlocked }) {
            currentScreen = .game(nextLevel)
        } else {
            // Check next difficulty
            switch level.difficulty {
            case .easy:
                if let normalLevel = gameManager.levels.first(where: { $0.id == "Normal_1" && $0.isUnlocked }) {
                    currentScreen = .game(normalLevel)
                } else {
                    currentScreen = .levels
                }
            case .normal:
                if let hardLevel = gameManager.levels.first(where: { $0.id == "Hard_1" && $0.isUnlocked }) {
                    currentScreen = .game(hardLevel)
                } else {
                    currentScreen = .levels
                }
            case .hard:
                currentScreen = .levels
            }
        }
    }
    
    private func exitGame() {
        cleanupTimers()
        savePlayTime()
        currentScreen = .levels
    }
    
    private func savePlayTime() {
        if let startTime = sessionStartTime {
            let playedSeconds = Int(Date().timeIntervalSince(startTime))
            if playedSeconds > 0 {
                gameManager.addPlayTime(playedSeconds)
            }
            sessionStartTime = nil
        }
    }
}

// MARK: - Player View
struct PlayerView: View {
    let bounce: Bool
    
    var body: some View {
        ZStack {
            // Glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppColors.accentPrimary.opacity(0.4), Color.clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 40
                    )
                )
                .frame(width: 80, height: 80)
            
            // Body
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [AppColors.accentPrimary, AppColors.accentPrimary.opacity(0.7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 50, height: 60)
                .overlay(
                    // Face
                    VStack(spacing: 8) {
                        // Eyes
                        HStack(spacing: 14) {
                            Circle()
                                .fill(AppColors.backgroundMain)
                                .frame(width: 10, height: 10)
                            Circle()
                                .fill(AppColors.backgroundMain)
                                .frame(width: 10, height: 10)
                        }
                        
                        // Smile
                        Path { path in
                            path.move(to: CGPoint(x: 10, y: 0))
                            path.addQuadCurve(to: CGPoint(x: 30, y: 0), control: CGPoint(x: 20, y: 10))
                        }
                        .stroke(AppColors.backgroundMain, lineWidth: 3)
                        .frame(width: 40, height: 12)
                    }
                    .offset(y: -2)
                )
                .shadow(color: AppColors.accentPrimary.opacity(0.5), radius: 10, x: 0, y: 5)
        }
        .scaleEffect(bounce ? 1.1 : 1.0)
        .animation(.spring(response: 0.15), value: bounce)
    }
}

// MARK: - Obstacle View
struct ObstacleView: View {
    let obstacle: Obstacle
    
    private var obstacleColor: Color {
        switch obstacle.type {
        case .spike: return Color(hex: "FF4757")
        case .barrier: return AppColors.highlightGold
        case .moving: return Color(hex: "9B59B6")
        }
    }
    
    var body: some View {
        ZStack {
            switch obstacle.type {
            case .spike:
                // Diamond shape
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [obstacleColor, obstacleColor.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: obstacle.type.width, height: obstacle.type.height)
                    .rotationEffect(.degrees(45))
                    .shadow(color: obstacleColor.opacity(0.5), radius: 8)
                
            case .barrier:
                // Horizontal bar
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(
                            colors: [obstacleColor, obstacleColor.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: obstacle.type.width, height: obstacle.type.height)
                    .shadow(color: obstacleColor.opacity(0.5), radius: 8)
                
            case .moving:
                // Circle
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [obstacleColor, obstacleColor.opacity(0.6)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 25
                        )
                    )
                    .frame(width: obstacle.type.width, height: obstacle.type.height)
                    .shadow(color: obstacleColor.opacity(0.5), radius: 8)
            }
        }
    }
}

#Preview {
    GameView(
        gameManager: GameManager.shared,
        currentScreen: .constant(.home),
        level: GameLevel(id: "Easy_1", difficulty: .easy, levelNumber: 1, isUnlocked: true, isCompleted: false, bestScore: 0)
    )
}
