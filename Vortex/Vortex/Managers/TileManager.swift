//
//  TileManager.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import UIKit

/// 麻将管理器 - 负责麻将的生成、管理和碰撞检测
class TileManager {
    /// 活跃的麻将视图
    private(set) var activeTiles: [MahjongTileView] = []
    
    /// 麻将生成策略
    private var generationStrategy: TileGenerationStrategy
    
    /// 麻将仓库
    private let tileRepository = MahjongTileRepository.sharedInstance
    
    /// 游戏参数
    private var parameters: GameParameters
    
    /// 游戏模式
    private let gameMode: GameplayArchetype
    
    /// 麻将容器视图
    private weak var containerView: UIView?
    
    /// 分界线Y坐标
    private var boundaryY: CGFloat = 0
    
    /// 麻将生成计时器
    private var spawnTimer: Timer?
    
    /// 麻将移动计时器
    private var movementTimer: Timer?
    
    /// 是否激活
    private var isActive = false
    
    // MARK: - 回调闭包
    
    /// 麻将越界回调
    var onTileCrossBoundary: (() -> Void)?
    
    /// 麻将生成回调
    var onTileSpawned: ((MahjongTileView) -> Void)?
    
    // MARK: - 初始化
    
    /// 初始化麻将管理器
    /// - Parameters:
    ///   - gameMode: 游戏模式
    ///   - parameters: 游戏参数
    ///   - strategy: 生成策略
    init(
        gameMode: GameplayArchetype,
        parameters: GameParameters,
        strategy: TileGenerationStrategy? = nil
    ) {
        self.gameMode = gameMode
        self.parameters = parameters
        self.generationStrategy = strategy ?? DefaultTileGenerationStrategy()
        
        print("🀄 [TileManager] 初始化 - 模式: \(gameMode.nomenclature)")
    }
    
    deinit {
        stop()
    }
    
    // MARK: - 生命周期管理
    
    /// 启动麻将管理器
    /// - Parameters:
    ///   - containerView: 麻将容器视图
    ///   - boundaryY: 分界线Y坐标
    func start(containerView: UIView, boundaryY: CGFloat) {
        guard !isActive else {
            print("⚠️ [TileManager] 已经在运行中")
            return
        }
        
        self.containerView = containerView
        self.boundaryY = boundaryY
        self.isActive = true
        
        print("▶️ [TileManager] 启动")
        print("   容器大小: \(containerView.bounds.size)")
        print("   分界线Y: \(boundaryY)")
        print("   生成间隔: \(parameters.spawnInterval)秒")
        print("   下落速度: \(parameters.fallingSpeed)")
        
        // 启动生成计时器
        spawnTimer = Timer.scheduledTimer(
            withTimeInterval: parameters.spawnInterval,
            repeats: true
        ) { [weak self] _ in
            self?.spawnTile()
        }
        
        // 启动移动计时器 (60 FPS)
        movementTimer = Timer.scheduledTimer(
            withTimeInterval: 1.0 / 60.0,
            repeats: true
        ) { [weak self] _ in
            self?.updateTilePositions()
        }
    }
    
    /// 停止麻将管理器
    func stop() {
        guard isActive else { return }
        
        isActive = false
        spawnTimer?.invalidate()
        movementTimer?.invalidate()
        spawnTimer = nil
        movementTimer = nil
        
        print("⏹️ [TileManager] 停止")
    }
    
    /// 暂停
    func pause() {
        spawnTimer?.fireDate = Date.distantFuture
        movementTimer?.fireDate = Date.distantFuture
        print("⏸️ [TileManager] 暂停")
    }
    
    /// 继续
    func resume() {
        spawnTimer?.fireDate = Date()
        movementTimer?.fireDate = Date()
        print("▶️ [TileManager] 继续")
    }
    
    /// 重置
    func reset() {
        // 移除所有麻将
        for tile in activeTiles {
            tile.removeFromSuperview()
        }
        activeTiles.removeAll()
        
        print("🔄 [TileManager] 重置")
    }
    
    // MARK: - 麻将生成与管理
    
    /// 生成一个麻将
    private func spawnTile() {
        guard isActive, let containerView = containerView else { return }
        guard let tileset = generationStrategy.generateNextTile() else {
            print("⚠️ [TileManager] 无法生成麻将")
            return
        }
        
        // 创建麻将视图
        let tileView = MahjongTileView(tileset: tileset, mode: gameMode)
        let tileHeight = parameters.tileWidth * 1.46
        tileView.bounds = CGRect(x: 0, y: 0, width: parameters.tileWidth, height: tileHeight)
        
        // 计算随机X位置
        let minX = parameters.tileWidth / 2 + 20
        let maxX = containerView.bounds.width - parameters.tileWidth / 2 - 20
        let randomX = CGFloat.random(in: minX...maxX)
        
        // 设置初始位置（在屏幕上方）
        let initialY = -tileHeight / 2
        tileView.center = CGPoint(x: randomX, y: initialY)
        
        // 添加到容器
        containerView.addSubview(tileView)
        
        // 应用动画
        tileView.initiateAnimation()
        
        // 添加到活跃列表
        activeTiles.append(tileView)
        
        // 触发回调
        onTileSpawned?(tileView)
        
        print("✨ [TileManager] 生成麻将 - 值: \(tileset.numericalValue), 位置: \(tileView.center)")
    }
    
    /// 更新麻将位置
    private func updateTilePositions() {
        guard isActive else { return }
        
        var shouldTriggerBoundary = false
        
        for tileView in activeTiles {
            // 更新位置
            tileView.center.y += parameters.fallingSpeed
            
            // 检查是否越界
            if tileView.center.y >= boundaryY {
                shouldTriggerBoundary = true
            }
        }
        
        // 触发越界回调
        if shouldTriggerBoundary {
            onTileCrossBoundary?()
        }
    }
    
    /// 消除指定数值的麻将
    /// - Parameter value: 麻将数值
    /// - Returns: 消除的麻将数量
    @discardableResult
    func eliminateTiles(withValue value: Int) -> Int {
        let matchingTiles = activeTiles.filter { $0.tileset.numericalValue == value }
        
        if matchingTiles.isEmpty {
            print("❌ [TileManager] 没有找到值为\(value)的麻将")
            return 0
        }
        
        print("✅ [TileManager] 消除\(matchingTiles.count)个值为\(value)的麻将")
        
        // 执行消除动画
        for tile in matchingTiles {
            tile.executeScaleDisappearance()
            activeTiles.removeAll { $0 === tile }
        }
        
        return matchingTiles.count
    }
    
    /// 清除所有麻将
    func clearAllTiles() {
        print("🧹 [TileManager] 清除所有麻将 - 数量: \(activeTiles.count)")
        
        for tile in activeTiles {
            tile.executeScaleDisappearance()
        }
        activeTiles.removeAll()
    }
    
    /// 获取指定数值的麻将数量
    /// - Parameter value: 麻将数值
    /// - Returns: 数量
    func getTileCount(withValue value: Int) -> Int {
        return activeTiles.filter { $0.tileset.numericalValue == value }.count
    }
    
    /// 获取活跃麻将总数
    var activeTileCount: Int {
        return activeTiles.count
    }
    
    // MARK: - 参数更新
    
    /// 更新游戏参数
    /// - Parameter parameters: 新参数
    func updateParameters(_ parameters: GameParameters) {
        self.parameters = parameters
        
        // 更新生成策略
        generationStrategy.adjustForDifficulty(
            GameConfigurationManager.shared.currentConfiguration.difficulty
        )
        
        // 更新计时器间隔
        if let spawnTimer = spawnTimer {
            spawnTimer.invalidate()
            self.spawnTimer = Timer.scheduledTimer(
                withTimeInterval: parameters.spawnInterval,
                repeats: true
            ) { [weak self] _ in
                self?.spawnTile()
            }
        }
        
        print("🔄 [TileManager] 参数已更新")
    }
}

// MARK: - 默认麻将生成策略
/// 默认麻将生成策略
class DefaultTileGenerationStrategy: TileGenerationStrategy {
    private let repository = MahjongTileRepository.sharedInstance
    private var difficulty: GameDifficulty = .medium
    
    func generateNextTile() -> MahjongTileset? {
        // 根据难度调整生成概率
        switch difficulty {
        case .easy:
            // 简单模式：更多低数值麻将
            if Bool.random() {
                let value = Int.random(in: 1...5)
                let tiles = repository.obtainTilesetsByNumericalValue(value)
                return tiles.randomElement()
            } else {
                return repository.procureArbitraryTileset()
            }
            
        case .hard, .expert:
            // 困难模式：更多高数值麻将
            if Bool.random() {
                let value = Int.random(in: 5...9)
                let tiles = repository.obtainTilesetsByNumericalValue(value)
                return tiles.randomElement()
            } else {
                return repository.procureArbitraryTileset()
            }
            
        default:
            // 中等和自定义模式：完全随机
            return repository.procureArbitraryTileset()
        }
    }
    
    func adjustForDifficulty(_ difficulty: GameDifficulty) {
        self.difficulty = difficulty
        print("🎯 [TileGenerationStrategy] 难度调整为: \(difficulty.displayName)")
    }
}
