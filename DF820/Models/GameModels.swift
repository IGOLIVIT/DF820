//
//  GameModels.swift
//  DF820
//

import Foundation

// MARK: - Difficulty
enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var obstacleSpeed: Double {
        switch self {
        case .easy: return 2.5
        case .normal: return 3.5
        case .hard: return 5.0
        }
    }
    
    var obstacleSpawnInterval: Double {
        switch self {
        case .easy: return 1.8
        case .normal: return 1.3
        case .hard: return 0.9
        }
    }
    
    var requiredScore: Int {
        switch self {
        case .easy: return 10
        case .normal: return 15
        case .hard: return 20
        }
    }
    
    var levelCount: Int {
        switch self {
        case .easy: return 5
        case .normal: return 5
        case .hard: return 5
        }
    }
}

// MARK: - Level
struct GameLevel: Identifiable, Codable {
    let id: String
    let difficulty: Difficulty
    let levelNumber: Int
    var isUnlocked: Bool
    var isCompleted: Bool
    var bestScore: Int
    
    var title: String {
        "Stage \(levelNumber)"
    }
    
    var description: String {
        switch difficulty {
        case .easy:
            return levelDescriptionsEasy[levelNumber - 1]
        case .normal:
            return levelDescriptionsNormal[levelNumber - 1]
        case .hard:
            return levelDescriptionsHard[levelNumber - 1]
        }
    }
    
    var requiredScore: Int {
        difficulty.requiredScore + (levelNumber - 1) * 3
    }
    
    var obstacleSpeed: Double {
        difficulty.obstacleSpeed + Double(levelNumber - 1) * 0.3
    }
    
    var spawnInterval: Double {
        max(0.5, difficulty.obstacleSpawnInterval - Double(levelNumber - 1) * 0.1)
    }
    
    private var levelDescriptionsEasy: [String] {
        [
            "Learn the basics of dodging",
            "Faster obstacles ahead",
            "Multiple lanes to navigate",
            "Timing becomes crucial",
            "Prove your early skills"
        ]
    }
    
    private var levelDescriptionsNormal: [String] {
        [
            "Patterns grow complex",
            "Quick reflexes required",
            "Double obstacle waves",
            "Narrow escape windows",
            "Master the rhythm"
        ]
    }
    
    private var levelDescriptionsHard: [String] {
        [
            "Elite challenges begin",
            "Relentless obstacle flow",
            "Split-second decisions",
            "Chaotic patterns emerge",
            "Ultimate trickster trial"
        ]
    }
}

// MARK: - Mask Reward
struct Mask: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let description: String
    let rarity: MaskRarity
    let requiredLevel: String
    var isUnlocked: Bool
    
    static func == (lhs: Mask, rhs: Mask) -> Bool {
        lhs.id == rhs.id
    }
}

enum MaskRarity: String, Codable {
    case common = "Common"
    case rare = "Rare"
    case epic = "Epic"
    case legendary = "Legendary"
    
    var glowColor: String {
        switch self {
        case .common: return "FFFFFF"
        case .rare: return "3DFF8A"
        case .epic: return "9B59B6"
        case .legendary: return "E8B23A"
        }
    }
}

// MARK: - Obstacle
struct Obstacle: Identifiable {
    let id = UUID()
    var lane: Int
    var yPosition: CGFloat
    let type: ObstacleType
    
    enum ObstacleType {
        case spike
        case barrier
        case moving
        
        var width: CGFloat {
            switch self {
            case .spike: return 50
            case .barrier: return 70
            case .moving: return 60
            }
        }
        
        var height: CGFloat {
            switch self {
            case .spike: return 40
            case .barrier: return 25
            case .moving: return 35
            }
        }
    }
}

// MARK: - Game Statistics
struct GameStatistics: Codable {
    var totalLevelsCompleted: Int
    var highestDifficulty: String
    var totalPlayTimeSeconds: Int
    
    static var empty: GameStatistics {
        GameStatistics(
            totalLevelsCompleted: 0,
            highestDifficulty: "None",
            totalPlayTimeSeconds: 0
        )
    }
    
    var formattedPlayTime: String {
        let hours = totalPlayTimeSeconds / 3600
        let minutes = (totalPlayTimeSeconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

