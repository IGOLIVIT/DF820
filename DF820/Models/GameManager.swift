//
//  GameManager.swift
//  DF820
//

import Foundation
import SwiftUI
import Combine

class GameManager: ObservableObject {
    static let shared = GameManager()
    
    // MARK: - Published Properties
    @Published var hasSeenOnboarding: Bool {
        didSet { saveProgress() }
    }
    @Published var levels: [GameLevel] = []
    @Published var masks: [Mask] = []
    @Published var statistics: GameStatistics
    @Published var currentDifficulty: Difficulty = .easy
    
    // MARK: - UserDefaults Keys
    private let onboardingKey = "hasSeenOnboarding"
    private let levelsKey = "gameLevels"
    private let masksKey = "gameMasks"
    private let statisticsKey = "gameStatistics"
    
    // MARK: - Initialization
    private init() {
        self.hasSeenOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
        self.statistics = GameStatistics.empty
        loadProgress()
    }
    
    // MARK: - Level Management
    func generateDefaultLevels() -> [GameLevel] {
        var allLevels: [GameLevel] = []
        
        for difficulty in Difficulty.allCases {
            for i in 1...difficulty.levelCount {
                let level = GameLevel(
                    id: "\(difficulty.rawValue)_\(i)",
                    difficulty: difficulty,
                    levelNumber: i,
                    isUnlocked: difficulty == .easy && i == 1,
                    isCompleted: false,
                    bestScore: 0
                )
                allLevels.append(level)
            }
        }
        return allLevels
    }
    
    func generateDefaultMasks() -> [Mask] {
        [
            Mask(id: "mask_01", name: "Shadow Veil", description: "A dark mask whispered of in ancient tales", rarity: .common, requiredLevel: "Easy_1", isUnlocked: false),
            Mask(id: "mask_02", name: "Jade Phantom", description: "Glows with mysterious emerald light", rarity: .common, requiredLevel: "Easy_2", isUnlocked: false),
            Mask(id: "mask_03", name: "Dusk Walker", description: "Worn by those who move unseen", rarity: .common, requiredLevel: "Easy_3", isUnlocked: false),
            Mask(id: "mask_04", name: "Silent Jester", description: "Laughs without making a sound", rarity: .rare, requiredLevel: "Easy_4", isUnlocked: false),
            Mask(id: "mask_05", name: "Twilight Dancer", description: "Shifts between shadow and light", rarity: .rare, requiredLevel: "Easy_5", isUnlocked: false),
            
            Mask(id: "mask_06", name: "Crimson Trickster", description: "Painted with the hue of daring", rarity: .rare, requiredLevel: "Normal_1", isUnlocked: false),
            Mask(id: "mask_07", name: "Storm Caller", description: "Crackles with electric energy", rarity: .rare, requiredLevel: "Normal_2", isUnlocked: false),
            Mask(id: "mask_08", name: "Void Weaver", description: "Threads of darkness spiral around it", rarity: .epic, requiredLevel: "Normal_3", isUnlocked: false),
            Mask(id: "mask_09", name: "Chaos Herald", description: "Announces the unpredictable", rarity: .epic, requiredLevel: "Normal_4", isUnlocked: false),
            Mask(id: "mask_10", name: "Eclipse Lord", description: "Blocks the light of certainty", rarity: .epic, requiredLevel: "Normal_5", isUnlocked: false),
            
            Mask(id: "mask_11", name: "Inferno Sage", description: "Burns with ancient wisdom", rarity: .epic, requiredLevel: "Hard_1", isUnlocked: false),
            Mask(id: "mask_12", name: "Frost Wraith", description: "Cold as the forgotten depths", rarity: .epic, requiredLevel: "Hard_2", isUnlocked: false),
            Mask(id: "mask_13", name: "Divine Prankster", description: "Mischief elevated to an art form", rarity: .legendary, requiredLevel: "Hard_3", isUnlocked: false),
            Mask(id: "mask_14", name: "Eternal Riddler", description: "Questions that echo forever", rarity: .legendary, requiredLevel: "Hard_4", isUnlocked: false),
            Mask(id: "mask_15", name: "Apex Deceiver", description: "The ultimate master of illusion", rarity: .legendary, requiredLevel: "Hard_5", isUnlocked: false)
        ]
    }
    
    func levels(for difficulty: Difficulty) -> [GameLevel] {
        levels.filter { $0.difficulty == difficulty }
    }
    
    func completeLevel(_ levelId: String, score: Int) {
        guard let index = levels.firstIndex(where: { $0.id == levelId }) else { return }
        
        let wasAlreadyCompleted = levels[index].isCompleted
        
        levels[index].isCompleted = true
        if score > levels[index].bestScore {
            levels[index].bestScore = score
        }
        
        // Unlock next level
        let currentLevel = levels[index]
        let nextLevelNumber = currentLevel.levelNumber + 1
        let nextLevelId = "\(currentLevel.difficulty.rawValue)_\(nextLevelNumber)"
        
        if let nextIndex = levels.firstIndex(where: { $0.id == nextLevelId }) {
            levels[nextIndex].isUnlocked = true
        } else {
            // Unlock first level of next difficulty
            switch currentLevel.difficulty {
            case .easy:
                if let normalIndex = levels.firstIndex(where: { $0.id == "Normal_1" }) {
                    levels[normalIndex].isUnlocked = true
                }
            case .normal:
                if let hardIndex = levels.firstIndex(where: { $0.id == "Hard_1" }) {
                    levels[hardIndex].isUnlocked = true
                }
            case .hard:
                break
            }
        }
        
        // Unlock corresponding mask (use levelId directly as it matches requiredLevel)
        if let maskIndex = masks.firstIndex(where: { $0.requiredLevel == levelId }) {
            masks[maskIndex].isUnlocked = true
        }
        
        // Update statistics only if this is the first completion
        if !wasAlreadyCompleted {
            statistics.totalLevelsCompleted += 1
            updateHighestDifficulty()
        }
        
        saveProgress()
    }
    
    func updateHighestDifficulty() {
        let completedHard = levels.filter { $0.difficulty == .hard && $0.isCompleted }.count
        let completedNormal = levels.filter { $0.difficulty == .normal && $0.isCompleted }.count
        let completedEasy = levels.filter { $0.difficulty == .easy && $0.isCompleted }.count
        
        if completedHard > 0 {
            statistics.highestDifficulty = "Hard"
        } else if completedNormal > 0 {
            statistics.highestDifficulty = "Normal"
        } else if completedEasy > 0 {
            statistics.highestDifficulty = "Easy"
        } else {
            statistics.highestDifficulty = "None"
        }
    }
    
    func addPlayTime(_ seconds: Int) {
        guard seconds > 0 else { return }
        statistics.totalPlayTimeSeconds += seconds
        saveProgress()
    }
    
    // MARK: - Persistence
    func saveProgress() {
        UserDefaults.standard.set(hasSeenOnboarding, forKey: onboardingKey)
        
        if let levelsData = try? JSONEncoder().encode(levels) {
            UserDefaults.standard.set(levelsData, forKey: levelsKey)
        }
        
        if let masksData = try? JSONEncoder().encode(masks) {
            UserDefaults.standard.set(masksData, forKey: masksKey)
        }
        
        if let statsData = try? JSONEncoder().encode(statistics) {
            UserDefaults.standard.set(statsData, forKey: statisticsKey)
        }
    }
    
    func loadProgress() {
        if let levelsData = UserDefaults.standard.data(forKey: levelsKey),
           let savedLevels = try? JSONDecoder().decode([GameLevel].self, from: levelsData) {
            levels = savedLevels
        } else {
            levels = generateDefaultLevels()
        }
        
        if let masksData = UserDefaults.standard.data(forKey: masksKey),
           let savedMasks = try? JSONDecoder().decode([Mask].self, from: masksData) {
            masks = savedMasks
        } else {
            masks = generateDefaultMasks()
        }
        
        if let statsData = UserDefaults.standard.data(forKey: statisticsKey),
           let savedStats = try? JSONDecoder().decode(GameStatistics.self, from: statsData) {
            statistics = savedStats
        }
    }
    
    func resetProgress() {
        hasSeenOnboarding = true
        levels = generateDefaultLevels()
        masks = generateDefaultMasks()
        statistics = GameStatistics.empty
        currentDifficulty = .easy
        saveProgress()
    }
    
    var unlockedMasksCount: Int {
        masks.filter { $0.isUnlocked }.count
    }
    
    var totalMasksCount: Int {
        masks.count
    }
}
