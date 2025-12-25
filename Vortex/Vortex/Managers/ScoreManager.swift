//
//  ScoreManager.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation

/// 分数管理器 - 负责管理游戏分数和连击系统
class ScoreManager {
    /// 当前分数
    private(set) var currentScore: Int = 0
    
    /// 连击数据
    private(set) var comboData = ComboData()
    
    /// 分数观察者列表
    private var observers: [WeakScoreObserver] = []
    
    /// 基础分数（每个麻将）
    private var baseScorePerTile: Int
    
    /// 是否启用连击系统
    private var comboEnabled: Bool
    
    /// 连击超时时间（秒）
    private let comboTimeout: TimeInterval = 3.0
    
    /// 连击检查计时器
    private var comboTimer: Timer?
    
    /// 最后消除时间
    private var lastEliminationTime: Date?
    
    // MARK: - 初始化
    
    /// 初始化分数管理器
    /// - Parameters:
    ///   - baseScore: 基础分数
    ///   - comboEnabled: 是否启用连击
    init(baseScore: Int = 10, comboEnabled: Bool = true) {
        self.baseScorePerTile = baseScore
        self.comboEnabled = comboEnabled
        print("💯 [ScoreManager] 初始化 - 基础分数: \(baseScore), 连击系统: \(comboEnabled)")
    }
    
    deinit {
        comboTimer?.invalidate()
    }
    
    // MARK: - 分数管理
    
    /// 添加分数
    /// - Parameter tiles: 消除的麻将数量
    func addScore(forTiles tiles: Int) {
        let baseScore = tiles * baseScorePerTile
        var finalScore = baseScore
        
        // 更新连击
        if comboEnabled {
            updateCombo()
            finalScore = Int(Double(baseScore) * comboData.multiplier)
            
            print("🎯 [ScoreManager] 消除\(tiles)个麻将 - 基础分数: \(baseScore), 连击: \(comboData.currentCombo)x, 倍数: \(comboData.multiplier)x, 最终分数: \(finalScore)")
        } else {
            print("🎯 [ScoreManager] 消除\(tiles)个麻将 - 分数: \(finalScore)")
        }
        
        // 增加总分
        let oldScore = currentScore
        currentScore += finalScore
        
        // 通知观察者
        notifyObservers(newScore: currentScore, delta: finalScore)
        
        // 记录统计
        ServiceLocator.shared.statisticsService?.recordEvent(.tileEliminated(value: 0, count: tiles))
        
        // 重置连击计时器
        resetComboTimer()
    }
    
    /// 更新连击
    private func updateCombo() {
        guard comboEnabled else { return }
        
        let now = Date()
        
        // 检查连击是否超时
        if let lastTime = lastEliminationTime,
           now.timeIntervalSince(lastTime) > comboTimeout {
            comboData.reset()
            print("⏱️ [ScoreManager] 连击超时，已重置")
        }
        
        // 增加连击
        comboData.increment()
        lastEliminationTime = now
        
        // 检查连击成就
        if comboData.currentCombo >= 5 {
            ServiceLocator.shared.achievementService?.checkAndUnlockAchievements(
                for: .comboAchieved(comboData.currentCombo)
            )
            ServiceLocator.shared.statisticsService?.recordEvent(.comboAchieved(count: comboData.currentCombo))
        }
    }
    
    /// 重置连击计时器
    private func resetComboTimer() {
        comboTimer?.invalidate()
        comboTimer = Timer.scheduledTimer(withTimeInterval: comboTimeout, repeats: false) { [weak self] _ in
            self?.handleComboTimeout()
        }
    }
    
    /// 处理连击超时
    private func handleComboTimeout() {
        if comboData.currentCombo > 0 {
            print("⏱️ [ScoreManager] 连击结束 - 最终连击: \(comboData.currentCombo)x")
            comboData.reset()
        }
    }
    
    /// 重置分数
    func resetScore() {
        currentScore = 0
        comboData.reset()
        lastEliminationTime = nil
        comboTimer?.invalidate()
        print("🔄 [ScoreManager] 分数已重置")
    }
    
    /// 获取当前连击倍数
    var currentMultiplier: Double {
        return comboEnabled ? comboData.multiplier : 1.0
    }
    
    /// 获取当前连击数
    var currentCombo: Int {
        return comboData.currentCombo
    }
    
    /// 获取最高连击数
    var maxCombo: Int {
        return comboData.maxCombo
    }
    
    // MARK: - 观察者管理
    
    /// 添加观察者
    /// - Parameter observer: 观察者
    func addObserver(_ observer: ScoreObserver) {
        // 移除已释放的观察者
        observers.removeAll { $0.observer == nil }
        
        // 添加新观察者
        observers.append(WeakScoreObserver(observer: observer))
        print("➕ [ScoreManager] 添加观察者")
    }
    
    /// 移除观察者
    /// - Parameter observer: 观察者
    func removeObserver(_ observer: ScoreObserver) {
        observers.removeAll { $0.observer === observer }
        print("➖ [ScoreManager] 移除观察者")
    }
    
    /// 通知所有观察者
    /// - Parameters:
    ///   - newScore: 新分数
    ///   - delta: 分数变化量
    private func notifyObservers(newScore: Int, delta: Int) {
        // 移除已释放的观察者
        observers.removeAll { $0.observer == nil }
        
        // 通知所有观察者
        for weakObserver in observers {
            weakObserver.observer?.scoreDidUpdate(newScore: newScore, delta: delta)
        }
    }
}

// MARK: - 弱引用包装器
/// 弱引用观察者包装器
private class WeakScoreObserver {
    weak var observer: ScoreObserver?
    
    init(observer: ScoreObserver) {
        self.observer = observer
    }
}
