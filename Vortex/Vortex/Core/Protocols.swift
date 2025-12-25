//
//  Protocols.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import UIKit

// MARK: - 游戏状态观察者协议
/// 游戏状态变化观察者协议
protocol GameStateObserver: AnyObject {
    /// 当游戏状态改变时调用
    /// - Parameter state: 新的游戏状态
    func gameStateDidChange(to state: GameState)
}

// MARK: - 分数观察者协议
/// 分数变化观察者协议
protocol ScoreObserver: AnyObject {
    /// 当分数更新时调用
    /// - Parameters:
    ///   - newScore: 新的分数
    ///   - delta: 分数变化量
    func scoreDidUpdate(newScore: Int, delta: Int)
}

// MARK: - 麻将生成策略协议
/// 麻将生成策略协议
protocol TileGenerationStrategy {
    /// 生成下一个麻将牌
    /// - Returns: 生成的麻将牌，如果无法生成则返回nil
    func generateNextTile() -> MahjongTileset?
    
    /// 根据游戏难度调整生成策略
    /// - Parameter difficulty: 难度级别
    func adjustForDifficulty(_ difficulty: GameDifficulty)
}

// MARK: - 游戏配置协议
/// 游戏配置提供者协议
protocol GameConfigurationProvider {
    /// 获取当前游戏配置
    var currentConfiguration: GameConfiguration { get }
    
    /// 更新游戏配置
    /// - Parameter configuration: 新的游戏配置
    func updateConfiguration(_ configuration: GameConfiguration)
}

// MARK: - 数据持久化协议
/// 数据持久化协议
protocol DataPersistenceService {
    /// 保存数据
    /// - Parameters:
    ///   - data: 要保存的数据
    ///   - key: 存储键
    func save<T: Codable>(_ data: T, forKey key: String) throws
    
    /// 加载数据
    /// - Parameter key: 存储键
    /// - Returns: 加载的数据
    func load<T: Codable>(forKey key: String) throws -> T?
    
    /// 删除数据
    /// - Parameter key: 存储键
    func delete(forKey key: String) throws
}

// MARK: - 音频服务协议
/// 音频服务协议
protocol AudioService {
    /// 播放音效
    /// - Parameter soundEffect: 音效类型
    func playSoundEffect(_ soundEffect: SoundEffect)
    
    /// 播放背景音乐
    /// - Parameter music: 背景音乐类型
    func playBackgroundMusic(_ music: BackgroundMusic)
    
    /// 停止背景音乐
    func stopBackgroundMusic()
    
    /// 设置音效音量
    /// - Parameter volume: 音量(0.0-1.0)
    func setSoundEffectVolume(_ volume: Float)
    
    /// 设置背景音乐音量
    /// - Parameter volume: 音量(0.0-1.0)
    func setMusicVolume(_ volume: Float)
}

// MARK: - 触觉反馈协议
/// 触觉反馈服务协议
protocol HapticFeedbackService {
    /// 触发触觉反馈
    /// - Parameter type: 触觉反馈类型
    func trigger(_ type: HapticFeedbackType)
}

// MARK: - 成就服务协议
/// 成就服务协议
protocol AchievementService {
    /// 检查并解锁成就
    /// - Parameter condition: 成就条件
    func checkAndUnlockAchievements(for condition: AchievementCondition)
    
    /// 获取所有成就
    /// - Returns: 成就列表
    func getAllAchievements() -> [Achievement]
    
    /// 获取已解锁的成就
    /// - Returns: 已解锁的成就列表
    func getUnlockedAchievements() -> [Achievement]
}

// MARK: - 统计服务协议
/// 统计服务协议
protocol StatisticsService {
    /// 记录游戏事件
    /// - Parameter event: 游戏事件
    func recordEvent(_ event: GameEvent)
    
    /// 获取统计数据
    /// - Returns: 统计数据
    func getStatistics() -> GameStatistics
    
    /// 重置统计数据
    func resetStatistics()
}

// MARK: - 主题服务协议
/// 主题服务协议
protocol ThemeService {
    /// 当前主题
    var currentTheme: GameTheme { get }
    
    /// 应用主题
    /// - Parameter theme: 要应用的主题
    func applyTheme(_ theme: GameTheme)
    
    /// 获取所有可用主题
    /// - Returns: 主题列表
    func getAllThemes() -> [GameTheme]
}

// MARK: - 动画协调器协议
/// 动画协调器协议
protocol AnimationCoordinator {
    /// 执行麻将消除动画
    /// - Parameters:
    ///   - tiles: 要消除的麻将视图
    ///   - completion: 完成回调
    func animateTileElimination(_ tiles: [MahjongTileView], completion: @escaping () -> Void)
    
    /// 执行分数增加动画
    /// - Parameters:
    ///   - score: 增加的分数
    ///   - position: 动画起始位置
    func animateScoreIncrease(_ score: Int, at position: CGPoint)
    
    /// 执行游戏结束动画
    /// - Parameter completion: 完成回调
    func animateGameOver(completion: @escaping () -> Void)
}

// MARK: - 粒子效果协议
/// 粒子效果生成器协议
protocol ParticleEffectGenerator {
    /// 在指定位置生成粒子效果
    /// - Parameters:
    ///   - type: 粒子效果类型
    ///   - position: 生成位置
    ///   - view: 父视图
    func generateParticleEffect(_ type: ParticleEffectType, at position: CGPoint, in view: UIView)
}

// MARK: - 游戏难度适配器协议
/// 游戏难度适配器协议
protocol GameDifficultyAdapter {
    /// 根据难度获取游戏参数
    /// - Parameter difficulty: 难度级别
    /// - Returns: 游戏参数
    func getGameParameters(for difficulty: GameDifficulty) -> GameParameters
    
    /// 动态调整难度
    /// - Parameter performance: 玩家表现数据
    /// - Returns: 建议的难度级别
    func adjustDifficulty(basedOn performance: PlayerPerformance) -> GameDifficulty
}
