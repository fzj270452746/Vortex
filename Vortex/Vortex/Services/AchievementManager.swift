//
//  AchievementManager.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation

/// 成就管理器 - 负责管理游戏成就系统
class AchievementManager: AchievementService {
    /// 单例实例
    static let shared = AchievementManager()
    
    /// 所有成就
    private var achievements: [Achievement] = []
    
    /// 持久化服务
    private let persistenceService: DataPersistenceService?
    
    /// 存储键
    private let achievementsKey = "com.vortex.achievements"
    
    /// 成就解锁回调
    var onAchievementUnlocked: ((Achievement) -> Void)?
    
    /// 私有初始化方法
    private init() {
        self.persistenceService = ServiceLocator.shared.persistenceService
        print("🏆 [AchievementManager] 初始化")
        loadAchievements()
    }
    
    /// 加载成就
    private func loadAchievements() {
        // 尝试从持久化加载
        if let savedAchievements: [Achievement] = try? persistenceService?.load(forKey: achievementsKey) ?? nil {
            achievements = savedAchievements
            print("📥 [AchievementManager] 已加载\(achievements.count)个成就")
        } else {
            // 创建默认成就
            achievements = createDefaultAchievements()
            saveAchievements()
            print("🆕 [AchievementManager] 已创建\(achievements.count)个默认成就")
        }
    }
    
    /// 保存成就
    private func saveAchievements() {
        do {
            try persistenceService?.save(achievements, forKey: achievementsKey)
            print("💾 [AchievementManager] 成就已保存")
        } catch {
            print("❌ [AchievementManager] 成就保存失败: \(error)")
        }
    }
    
    /// 创建默认成就
    private func createDefaultAchievements() -> [Achievement] {
        return [
            // 分数成就
            Achievement.make(
                id: "score_100",
                title: "First Steps",
                description: "Reach a score of 100",
                iconName: "star.fill",
                points: 10,
                condition: "score_100"
            ),
            Achievement.make(
                id: "score_500",
                title: "Getting Started",
                description: "Reach a score of 500",
                iconName: "star.fill",
                points: 20,
                condition: "score_500"
            ),
            Achievement.make(
                id: "score_1000",
                title: "Expert Player",
                description: "Reach a score of 1000",
                iconName: "star.fill",
                points: 50,
                condition: "score_1000"
            ),
            Achievement.make(
                id: "score_2000",
                title: "Master",
                description: "Reach a score of 2000",
                iconName: "crown.fill",
                points: 100,
                condition: "score_2000"
            ),
            
            // 连击成就
            Achievement.make(
                id: "combo_5",
                title: "Combo Starter",
                description: "Achieve a 5x combo",
                iconName: "bolt.fill",
                points: 15,
                condition: "combo_5"
            ),
            Achievement.make(
                id: "combo_10",
                title: "Combo Master",
                description: "Achieve a 10x combo",
                iconName: "bolt.fill",
                points: 30,
                condition: "combo_10"
            ),
            Achievement.make(
                id: "combo_20",
                title: "Combo Legend",
                description: "Achieve a 20x combo",
                iconName: "bolt.fill",
                points: 75,
                condition: "combo_20"
            ),
            
            // 游戏场次成就
            Achievement.make(
                id: "games_10",
                title: "Dedicated",
                description: "Play 10 games",
                iconName: "gamecontroller.fill",
                points: 20,
                condition: "games_10"
            ),
            Achievement.make(
                id: "games_50",
                title: "Enthusiast",
                description: "Play 50 games",
                iconName: "gamecontroller.fill",
                points: 50,
                condition: "games_50"
            ),
            Achievement.make(
                id: "games_100",
                title: "Veteran",
                description: "Play 100 games",
                iconName: "gamecontroller.fill",
                points: 100,
                condition: "games_100"
            ),
            
            // 模式成就
            Achievement.make(
                id: "mode_classical",
                title: "Classic Champion",
                description: "Complete Standard Mode",
                iconName: "checkmark.seal.fill",
                points: 25,
                condition: "mode_classical"
            ),
            Achievement.make(
                id: "mode_rotation",
                title: "Rotation Master",
                description: "Complete Rotational Angle Mode",
                iconName: "arrow.triangle.2.circlepath",
                points: 40,
                condition: "mode_rotation"
            ),
            Achievement.make(
                id: "mode_spin",
                title: "Spin Specialist",
                description: "Complete Perpetual Spin Mode",
                iconName: "tornado",
                points: 60,
                condition: "mode_spin"
            ),
            
            // 难度成就
            Achievement.make(
                id: "difficulty_hard",
                title: "Challenge Accepted",
                description: "Beat Hard difficulty",
                iconName: "flame.fill",
                points: 50,
                condition: "difficulty_hard"
            ),
            Achievement.make(
                id: "difficulty_expert",
                title: "True Expert",
                description: "Beat Expert difficulty",
                iconName: "flame.fill",
                points: 100,
                condition: "difficulty_expert"
            ),
            
            // 特殊成就
            Achievement.make(
                id: "perfect_game",
                title: "Perfectionist",
                description: "Complete a perfect game with no misses",
                iconName: "sparkles",
                points: 150,
                condition: "perfect_game"
            )
        ]
    }
    
    // MARK: - AchievementService
    
    /// 检查并解锁成就
    func checkAndUnlockAchievements(for condition: AchievementCondition) {
        let conditionString = conditionToString(condition)
        
        for index in achievements.indices {
            var achievement = achievements[index]
            
            // 跳过已解锁的成就
            guard !achievement.isUnlocked else { continue }
            
            // 检查条件是否匹配
            if shouldUnlock(achievement: achievement, for: condition) {
                achievement.isUnlocked = true
                achievement.unlockedDate = Date()
                achievements[index] = achievement
                
                print("🎉 [AchievementManager] 成就解锁: \(achievement.title)")
                
                // 保存
                saveAchievements()
                
                // 触发回调
                onAchievementUnlocked?(achievement)
                
                // 播放音效
                ServiceLocator.shared.audioService?.playSoundEffect(.achievement)
                ServiceLocator.shared.hapticService?.trigger(.success)
                
                // 记录事件
                ServiceLocator.shared.statisticsService?.recordEvent(.achievementUnlocked(achievement: achievement))
            }
        }
    }
    
    /// 获取所有成就
    func getAllAchievements() -> [Achievement] {
        return achievements
    }
    
    /// 获取已解锁的成就
    func getUnlockedAchievements() -> [Achievement] {
        return achievements.filter { $0.isUnlocked }
    }
    
    // MARK: - 辅助方法
    
    /// 条件转字符串
    private func conditionToString(_ condition: AchievementCondition) -> String {
        switch condition {
        case .scoreReached(let score):
            return "score_\(score)"
        case .gamesPlayed(let count):
            return "games_\(count)"
        case .comboAchieved(let combo):
            return "combo_\(combo)"
        case .perfectGame:
            return "perfect_game"
        case .speedRun(let time):
            return "speedrun_\(Int(time))"
        case .modeCompleted(let mode):
            return "mode_\(mode.rawValue)"
        case .difficultyBeaten(let difficulty):
            return "difficulty_\(difficulty.rawValue)"
        }
    }
    
    /// 判断是否应该解锁成就
    private func shouldUnlock(achievement: Achievement, for condition: AchievementCondition) -> Bool {
        switch condition {
        case .scoreReached(let score):
            // 检查分数成就
            if achievement.condition.hasPrefix("score_"),
               let requiredScore = Int(achievement.condition.replacingOccurrences(of: "score_", with: "")),
               score >= requiredScore {
                return true
            }
            
        case .gamesPlayed(let count):
            // 检查游戏场次成就
            if achievement.condition.hasPrefix("games_"),
               let requiredGames = Int(achievement.condition.replacingOccurrences(of: "games_", with: "")),
               count >= requiredGames {
                return true
            }
            
        case .comboAchieved(let combo):
            // 检查连击成就
            if achievement.condition.hasPrefix("combo_"),
               let requiredCombo = Int(achievement.condition.replacingOccurrences(of: "combo_", with: "")),
               combo >= requiredCombo {
                return true
            }
            
        case .perfectGame:
            return achievement.condition == "perfect_game"
            
        case .speedRun:
            return achievement.condition.hasPrefix("speedrun_")
            
        case .modeCompleted(let mode):
            return achievement.condition == "mode_\(mode.rawValue)"
            
        case .difficultyBeaten(let difficulty):
            return achievement.condition == "difficulty_\(difficulty.rawValue)"
        }
        
        return false
    }
    
    /// 重置所有成就
    func resetAllAchievements() {
        for index in achievements.indices {
            achievements[index].isUnlocked = false
            achievements[index].unlockedDate = nil
        }
        saveAchievements()
        print("🔄 [AchievementManager] 所有成就已重置")
    }
    
    /// 获取成就完成度
    var completionPercentage: Double {
        let unlockedCount = achievements.filter { $0.isUnlocked }.count
        return Double(unlockedCount) / Double(achievements.count) * 100
    }
    
    /// 获取总成就点数
    var totalPoints: Int {
        return achievements.filter { $0.isUnlocked }.reduce(0) { $0 + $1.points }
    }
}
