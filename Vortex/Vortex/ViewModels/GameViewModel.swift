//
//  GameViewModel.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import UIKit

/// 游戏视图模型 - 协调游戏的各个管理器
class GameViewModel {
    /// 游戏状态管理器
    let stateManager: GameStateManager
    
    /// 分数管理器
    let scoreManager: ScoreManager
    
    /// 麻将管理器
    let tileManager: TileManager
    
    /// 游戏配置
    private let configuration: GameConfiguration
    
    /// 游戏模式
    let gameMode: GameplayArchetype
    
    /// 游戏难度
    let difficulty: GameDifficulty
    
    /// 游戏结束回调
    var onGameOver: ((Int, TimeInterval) -> Void)?
    
    /// 分数更新回调
    var onScoreUpdate: ((Int, Int) -> Void)?
    
    /// 连击更新回调
    var onComboUpdate: ((Int, Double) -> Void)?
    
    /// 统计服务
    private let statisticsService: StatisticsService?
    
    /// 成就服务
    private let achievementService: AchievementService?
    
    /// 音频服务
    private let audioService: AudioService?
    
    /// 触觉反馈服务
    private let hapticService: HapticFeedbackService?
    
    // MARK: - 初始化
    
    /// 初始化游戏视图模型
    /// - Parameter configuration: 游戏配置
    init(configuration: GameConfiguration) {
        self.configuration = configuration
        self.gameMode = configuration.gameMode
        self.difficulty = configuration.difficulty
        
        // 初始化管理器
        self.stateManager = GameStateManager()
        self.scoreManager = ScoreManager(
            baseScore: configuration.parameters.scorePerTile,
            comboEnabled: configuration.parameters.enableComboSystem
        )
        self.tileManager = TileManager(
            gameMode: configuration.gameMode,
            parameters: configuration.parameters
        )
        
        // 获取服务
        self.statisticsService = ServiceLocator.shared.statisticsService
        self.achievementService = ServiceLocator.shared.achievementService
        self.audioService = ServiceLocator.shared.audioService
        self.hapticService = ServiceLocator.shared.hapticService
        
        // 配置回调
        setupCallbacks()
        
        print("🎮 [GameViewModel] 初始化完成")
        print("   模式: \(gameMode.nomenclature)")
        print("   难度: \(difficulty.displayName)")
    }
    
    /// 配置回调
    private func setupCallbacks() {
        // 麻将越界回调
        tileManager.onTileCrossBoundary = { [weak self] in
            self?.handleGameOver()
        }
        
        // 麻将生成回调
        tileManager.onTileSpawned = { [weak self] tile in
            self?.audioService?.playSoundEffect(.buttonTap)
        }
        
        // 分数观察
        scoreManager.addObserver(self)
    }
    
    // MARK: - 游戏控制
    
    /// 启动游戏
    /// - Parameters:
    ///   - containerView: 麻将容器视图
    ///   - boundaryY: 分界线Y坐标
    func startGame(containerView: UIView, boundaryY: CGFloat) {
        print("\n🎮 ========== 游戏开始 ==========")
        print("模式: \(gameMode.nomenclature)")
        print("难度: \(difficulty.displayName)")
        print("===================================\n")
        
        // 重置状态
        stateManager.resetGame()
        scoreManager.resetScore()
        tileManager.reset()
        
        // 启动游戏
        stateManager.startGame()
        tileManager.start(containerView: containerView, boundaryY: boundaryY)
        
        // 播放背景音乐
        audioService?.playBackgroundMusic(.gameplay)
        
        // 记录游戏开始事件
        statisticsService?.recordEvent(.gameStarted(mode: gameMode, difficulty: difficulty))
    }
    
    /// 暂停游戏
    func pauseGame() {
        stateManager.pauseGame()
        tileManager.pause()
        audioService?.stopBackgroundMusic()
        print("⏸️ [GameViewModel] 游戏暂停")
    }
    
    /// 继续游戏
    func resumeGame() {
        stateManager.resumeGame()
        tileManager.resume()
        audioService?.playBackgroundMusic(.gameplay)
        print("▶️ [GameViewModel] 游戏继续")
    }
    
    /// 结束游戏
    private func handleGameOver() {
        guard stateManager.isPlaying else { return }
        
        stateManager.endGame()
        tileManager.stop()
        
        let finalScore = scoreManager.currentScore
        let duration = stateManager.gameDuration
        
        print("\n🏁 ========== 游戏结束 ==========")
        print("最终分数: \(finalScore)")
        print("游戏时长: \(String(format: "%.1f", duration))秒")
        print("最高连击: \(scoreManager.maxCombo)x")
        print("===================================\n")
        
        // 播放游戏结束音效
        audioService?.playSoundEffect(.gameOver)
        audioService?.stopBackgroundMusic()
        
        // 触觉反馈
        hapticService?.trigger(.warning)
        
        // 保存游戏记录
        saveGameRecord(score: finalScore, duration: duration)
        
        // 记录统计
        statisticsService?.recordEvent(.gameEnded(score: finalScore, duration: duration))
        
        // 检查成就
        checkAchievements(score: finalScore)
        
        // 触发回调
        onGameOver?(finalScore, duration)
    }
    
    /// 重新开始游戏
    /// - Parameters:
    ///   - containerView: 麻将容器视图
    ///   - boundaryY: 分界线Y坐标
    func restartGame(containerView: UIView, boundaryY: CGFloat) {
        tileManager.stop()
        startGame(containerView: containerView, boundaryY: boundaryY)
        print("🔄 [GameViewModel] 游戏重新开始")
    }
    
    // MARK: - 游戏操作
    
    /// 消除指定数值的麻将
    /// - Parameter value: 麻将数值
    func eliminateTiles(withValue value: Int) {
        guard stateManager.isPlaying else { return }
        
        let count = tileManager.eliminateTiles(withValue: value)
        
        if count > 0 {
            // 增加分数
            scoreManager.addScore(forTiles: count)
            
            // 播放音效
            if scoreManager.currentCombo >= 3 {
                audioService?.playSoundEffect(.combo)
            } else {
                audioService?.playSoundEffect(.tileElimination)
            }
            
            // 触觉反馈
            if scoreManager.currentCombo >= 5 {
                hapticService?.trigger(.heavy)
            } else {
                hapticService?.trigger(.light)
            }
            
            print("✅ [GameViewModel] 消除成功 - 值: \(value), 数量: \(count)")
        } else {
            // 失误
            audioService?.playSoundEffect(.warning)
            hapticService?.trigger(.error)
            statisticsService?.recordEvent(.tileMissed(value: value))
            
            print("❌ [GameViewModel] 消除失败 - 值: \(value)")
        }
    }
    
    /// 使用清屏道具
    func useClearScreenPowerUp() {
        let count = tileManager.activeTileCount
        tileManager.clearAllTiles()
        scoreManager.addScore(forTiles: count)
        
        audioService?.playSoundEffect(.powerUp)
        hapticService?.trigger(.success)
        
        print("💥 [GameViewModel] 使用清屏道具 - 清除\(count)个麻将")
    }
    
    // MARK: - 数据管理
    
    /// 保存游戏记录
    private func saveGameRecord(score: Int, duration: TimeInterval) {
        let record = GameArchiveEntry(
            uniqueIdentifier: UUID().uuidString,
            finalTally: score,
            gameplayArchetype: gameMode.rawValue,
            chronologicalTimestamp: Date()
        )
        
        ArchiveRepository.sharedInstance.preserveGameRecord(record)
        print("💾 [GameViewModel] 游戏记录已保存")
    }
    
    /// 检查成就
    private func checkAchievements(score: Int) {
        achievementService?.checkAndUnlockAchievements(for: .scoreReached(score))
        achievementService?.checkAndUnlockAchievements(for: .modeCompleted(gameMode))
        achievementService?.checkAndUnlockAchievements(for: .difficultyBeaten(difficulty))
        
        if scoreManager.maxCombo >= 10 {
            achievementService?.checkAndUnlockAchievements(for: .comboAchieved(scoreManager.maxCombo))
        }
    }
    
    // MARK: - 获取数据
    
    /// 当前分数
    var currentScore: Int {
        return scoreManager.currentScore
    }
    
    /// 当前连击
    var currentCombo: Int {
        return scoreManager.currentCombo
    }
    
    /// 当前连击倍数
    var currentMultiplier: Double {
        return scoreManager.currentMultiplier
    }
    
    /// 游戏时长
    var gameDuration: TimeInterval {
        return stateManager.gameDuration
    }
    
    /// 是否正在游戏中
    var isPlaying: Bool {
        return stateManager.isPlaying
    }
    
    /// 活跃麻将数量
    var activeTileCount: Int {
        return tileManager.activeTileCount
    }
}

// MARK: - ScoreObserver
extension GameViewModel: ScoreObserver {
    func scoreDidUpdate(newScore: Int, delta: Int) {
        // 触发分数更新回调
        onScoreUpdate?(newScore, delta)
        
        // 触发连击更新回调
        onComboUpdate?(scoreManager.currentCombo, scoreManager.currentMultiplier)
        
        // 检查最高分
        if let stats = statisticsService?.getStatistics(), newScore > stats.highestScore {
            statisticsService?.recordEvent(.highScoreAchieved(score: newScore))
            achievementService?.checkAndUnlockAchievements(for: .scoreReached(newScore))
        }
    }
}
