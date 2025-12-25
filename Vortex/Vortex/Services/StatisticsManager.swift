//
//  StatisticsManager.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation

/// 统计管理器 - 负责记录和管理游戏统计数据
class StatisticsManager: StatisticsService {
    /// 单例实例
    static let shared = StatisticsManager()
    
    /// 统计数据
    private var statistics: GameStatistics
    
    /// 持久化服务
    private let persistenceService: DataPersistenceService?
    
    /// 存储键
    private let statisticsKey = "com.vortex.statistics"
    
    /// 私有初始化方法
    private init() {
        self.persistenceService = ServiceLocator.shared.persistenceService
        
        // 加载统计数据
        if let savedStats: GameStatistics = try? persistenceService?.load(forKey: statisticsKey) ?? nil {
            self.statistics = savedStats
            print("📊 [StatisticsManager] 已加载统计数据")
        } else {
            self.statistics = GameStatistics.makeDefault()
            print("🆕 [StatisticsManager] 创建新统计数据")
        }
        
        printStatistics()
    }
    
    /// 保存统计数据
    private func saveStatistics() {
        do {
            try persistenceService?.save(statistics, forKey: statisticsKey)
        } catch {
            print("❌ [StatisticsManager] 统计数据保存失败: \(error)")
        }
    }
    
    // MARK: - StatisticsService
    
    /// 记录游戏事件
    func recordEvent(_ event: GameEvent) {
        switch event {
        case .gameStarted(let mode, let difficulty):
            print("📝 [StatisticsManager] 游戏开始 - 模式: \(mode.nomenclature), 难度: \(difficulty.displayName)")
            
        case .gameEnded(let score, let duration):
            statistics.totalGamesPlayed += 1
            statistics.totalPlayTime += duration
            statistics.totalScore += score
            
            if score > statistics.highestScore {
                statistics.highestScore = score
                print("🎉 [StatisticsManager] 新纪录! 最高分: \(score)")
            }
            
            saveStatistics()
            print("📝 [StatisticsManager] 游戏结束 - 分数: \(score), 时长: \(String(format: "%.1f", duration))秒")
            
        case .tileEliminated(_, let count):
            statistics.totalTilesEliminated += count
            saveStatistics()
            
        case .tileMissed:
            statistics.totalMisses += 1
            saveStatistics()
            
        case .comboAchieved(let count):
            if count > statistics.highestCombo {
                statistics.highestCombo = count
                saveStatistics()
                print("⚡ [StatisticsManager] 新纪录! 最高连击: \(count)x")
            }
            
        case .achievementUnlocked:
            statistics.achievementsUnlocked += 1
            saveStatistics()
            
        case .highScoreAchieved(let score):
            print("🏆 [StatisticsManager] 创造新纪录: \(score)分")
            
        case .difficultyChanged(let from, let to):
            print("🎯 [StatisticsManager] 难度变更: \(from.displayName) -> \(to.displayName)")
        }
    }
    
    /// 获取统计数据
    func getStatistics() -> GameStatistics {
        return statistics
    }
    
    /// 重置统计数据
    func resetStatistics() {
        statistics = GameStatistics.makeDefault()
        saveStatistics()
        print("🔄 [StatisticsManager] 统计数据已重置")
    }
    
    // MARK: - 额外方法
    
    /// 打印统计信息
    func printStatistics() {
        print("\n📊 ========== 游戏统计 ==========")
        print("总游戏次数: \(statistics.totalGamesPlayed)")
        print("总游戏时长: \(String(format: "%.1f", statistics.totalPlayTime / 60))分钟")
        print("最高分: \(statistics.highestScore)")
        print("平均分: \(String(format: "%.1f", statistics.averageScore))")
        print("最高连击: \(statistics.highestCombo)x")
        print("消除麻将: \(statistics.totalTilesEliminated)个")
        print("失误次数: \(statistics.totalMisses)次")
        print("准确率: \(String(format: "%.1f", statistics.accuracy))%")
        print("解锁成就: \(statistics.achievementsUnlocked)个")
        print("===================================\n")
    }
    
    /// 记录模式游戏
    func recordGameForMode(_ mode: GameplayArchetype) {
        let key = mode.nomenclature
        statistics.gamesByMode[key, default: 0] += 1
        saveStatistics()
    }
    
    /// 记录难度游戏
    func recordGameForDifficulty(_ difficulty: GameDifficulty) {
        let key = difficulty.displayName
        statistics.gamesByDifficulty[key, default: 0] += 1
        saveStatistics()
    }
    
    /// 获取游戏时长格式化字符串
    func getFormattedPlayTime() -> String {
        let hours = Int(statistics.totalPlayTime) / 3600
        let minutes = (Int(statistics.totalPlayTime) % 3600) / 60
        let seconds = Int(statistics.totalPlayTime) % 60
        
        if hours > 0 {
            return String(format: "%dh %dm %ds", hours, minutes, seconds)
        } else if minutes > 0 {
            return String(format: "%dm %ds", minutes, seconds)
        } else {
            return String(format: "%ds", seconds)
        }
    }
}
