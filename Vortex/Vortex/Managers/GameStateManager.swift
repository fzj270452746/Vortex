//
//  GameStateManager.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation

/// 游戏状态管理器 - 负责管理游戏的整体状态
class GameStateManager {
    /// 当前游戏状态
    private(set) var currentState: GameState = .idle
    
    /// 状态观察者列表
    private var observers: [WeakGameStateObserver] = []
    
    /// 游戏开始时间
    private(set) var gameStartTime: Date?
    
    /// 游戏结束时间
    private(set) var gameEndTime: Date?
    
    /// 游戏持续时间
    var gameDuration: TimeInterval {
        guard let startTime = gameStartTime else { return 0 }
        let endTime = gameEndTime ?? Date()
        return endTime.timeIntervalSince(startTime)
    }
    
    /// 是否正在游戏中
    var isPlaying: Bool {
        return currentState == .playing
    }
    
    /// 是否暂停
    var isPaused: Bool {
        return currentState == .paused
    }
    
    /// 是否游戏结束
    var isGameOver: Bool {
        return currentState == .gameOver
    }
    
    // MARK: - 初始化
    init() {
        print("🎮 [GameStateManager] 初始化")
    }
    
    // MARK: - 状态管理
    
    /// 转换游戏状态
    /// - Parameter newState: 新状态
    func transitionTo(_ newState: GameState) {
        let oldState = currentState
        currentState = newState
        
        print("🔄 [GameStateManager] 状态变化: \(oldState) -> \(newState)")
        
        // 根据状态更新时间戳
        switch newState {
        case .playing:
            if gameStartTime == nil {
                gameStartTime = Date()
            }
        case .gameOver:
            gameEndTime = Date()
        default:
            break
        }
        
        // 通知观察者
        notifyObservers(newState: newState)
    }
    
    /// 开始游戏
    func startGame() {
        transitionTo(.playing)
    }
    
    /// 暂停游戏
    func pauseGame() {
        guard isPlaying else { return }
        transitionTo(.paused)
    }
    
    /// 继续游戏
    func resumeGame() {
        guard isPaused else { return }
        transitionTo(.playing)
    }
    
    /// 结束游戏
    func endGame() {
        transitionTo(.gameOver)
    }
    
    /// 重置游戏
    func resetGame() {
        transitionTo(.ready)
        gameStartTime = nil
        gameEndTime = nil
        print("🔄 [GameStateManager] 游戏已重置")
    }
    
    // MARK: - 观察者管理
    
    /// 添加观察者
    /// - Parameter observer: 观察者
    func addObserver(_ observer: GameStateObserver) {
        // 移除已释放的观察者
        observers.removeAll { $0.observer == nil }
        
        // 添加新观察者
        observers.append(WeakGameStateObserver(observer: observer))
        print("➕ [GameStateManager] 添加观察者")
    }
    
    /// 移除观察者
    /// - Parameter observer: 观察者
    func removeObserver(_ observer: GameStateObserver) {
        observers.removeAll { $0.observer === observer }
        print("➖ [GameStateManager] 移除观察者")
    }
    
    /// 通知所有观察者
    /// - Parameter newState: 新状态
    private func notifyObservers(newState: GameState) {
        // 移除已释放的观察者
        observers.removeAll { $0.observer == nil }
        
        // 通知所有观察者
        for weakObserver in observers {
            weakObserver.observer?.gameStateDidChange(to: newState)
        }
    }
}

// MARK: - 弱引用包装器
/// 弱引用观察者包装器
private class WeakGameStateObserver {
    weak var observer: GameStateObserver?
    
    init(observer: GameStateObserver) {
        self.observer = observer
    }
}
