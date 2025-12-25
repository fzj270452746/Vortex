//
//  GameConfiguration.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import UIKit

// MARK: - 游戏状态枚举
/// 游戏状态
enum GameState {
    case idle           // 空闲
    case ready          // 准备就绪
    case playing        // 游戏中
    case paused         // 暂停
    case gameOver       // 游戏结束
}

// MARK: - 游戏难度枚举
/// 游戏难度级别
enum GameDifficulty: String, Codable {
    case easy           // 简单
    case medium         // 中等
    case hard           // 困难
    case expert         // 专家
    case custom         // 自定义
    
    /// 难度名称
    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        case .expert: return "Expert"
        case .custom: return "Custom"
        }
    }
    
    /// 难度描述
    var description: String {
        switch self {
        case .easy: return "Slow speed, more time to react"
        case .medium: return "Moderate speed, balanced gameplay"
        case .hard: return "Fast speed, challenging experience"
        case .expert: return "Extreme speed, for masters only"
        case .custom: return "Customize your own parameters"
        }
    }
}

// MARK: - 游戏配置结构
/// 游戏配置
struct GameConfiguration: Codable {
    /// 游戏模式
    var gameMode: GameplayArchetype
    
    /// 难度级别
    var difficulty: GameDifficulty
    
    /// 游戏参数
    var parameters: GameParameters
    
    /// 音频设置
    var audioSettings: AudioSettings
    
    /// 显示设置
    var displaySettings: DisplaySettings
    
    /// 创建默认配置
    static func makeDefault() -> GameConfiguration {
        return GameConfiguration(
            gameMode: .classical,
            difficulty: .medium,
            parameters: GameParameters.makeDefault(),
            audioSettings: AudioSettings.makeDefault(),
            displaySettings: DisplaySettings.makeDefault()
        )
    }
}

// MARK: - 游戏参数结构
/// 游戏参数
struct GameParameters: Codable {
    /// 麻将宽度
    var tileWidth: CGFloat
    
    /// 麻将下落速度
    var fallingSpeed: CGFloat
    
    /// 麻将生成间隔
    var spawnInterval: TimeInterval
    
    /// 按钮区域高度
    var buttonZoneHeight: CGFloat
    
    /// 每个麻将的分数
    var scorePerTile: Int
    
    /// 连击奖励倍数
    var comboMultiplier: Double
    
    /// 是否启用连击系统
    var enableComboSystem: Bool
    
    /// 是否启用能量系统
    var enablePowerUps: Bool
    
    /// 创建默认参数
    static func makeDefault() -> GameParameters {
        return GameParameters(
            tileWidth: 50,
            fallingSpeed: 1.5,
            spawnInterval: 1.2,
            buttonZoneHeight: 120,
            scorePerTile: 10,
            comboMultiplier: 1.5,
            enableComboSystem: true,
            enablePowerUps: false
        )
    }
    
    /// 根据难度创建参数
    static func makeForDifficulty(_ difficulty: GameDifficulty) -> GameParameters {
        var params = makeDefault()
        
        switch difficulty {
        case .easy:
            params.fallingSpeed = 1.0
            params.spawnInterval = 1.8
            params.scorePerTile = 10
            
        case .medium:
            params.fallingSpeed = 1.5
            params.spawnInterval = 1.2
            params.scorePerTile = 15
            
        case .hard:
            params.fallingSpeed = 2.2
            params.spawnInterval = 0.9
            params.scorePerTile = 20
            
        case .expert:
            params.fallingSpeed = 3.0
            params.spawnInterval = 0.6
            params.scorePerTile = 30
            
        case .custom:
            break
        }
        
        return params
    }
}

// MARK: - 音频设置结构
/// 音频设置
struct AudioSettings: Codable {
    /// 是否启用音效
    var soundEffectsEnabled: Bool
    
    /// 音效音量
    var soundEffectVolume: Float
    
    /// 是否启用背景音乐
    var musicEnabled: Bool
    
    /// 背景音乐音量
    var musicVolume: Float
    
    /// 是否启用触觉反馈
    var hapticFeedbackEnabled: Bool
    
    /// 创建默认设置
    static func makeDefault() -> AudioSettings {
        return AudioSettings(
            soundEffectsEnabled: true,
            soundEffectVolume: 0.7,
            musicEnabled: true,
            musicVolume: 0.5,
            hapticFeedbackEnabled: true
        )
    }
}

// MARK: - 显示设置结构
/// 显示设置
struct DisplaySettings: Codable {
    /// 是否显示FPS
    var showFPS: Bool
    
    /// 是否显示连击数
    var showCombo: Bool
    
    /// 是否启用粒子效果
    var enableParticleEffects: Bool
    
    /// 是否启用屏幕震动
    var enableScreenShake: Bool
    
    /// 动画质量 (0.0-1.0)
    var animationQuality: Float
    
    /// 创建默认设置
    static func makeDefault() -> DisplaySettings {
        return DisplaySettings(
            showFPS: false,
            showCombo: true,
            enableParticleEffects: true,
            enableScreenShake: true,
            animationQuality: 1.0
        )
    }
}

// MARK: - 玩家表现数据
/// 玩家表现数据
struct PlayerPerformance {
    /// 准确率
    var accuracy: Double
    
    /// 反应时间（秒）
    var averageReactionTime: TimeInterval
    
    /// 最高连击数
    var maxCombo: Int
    
    /// 失误次数
    var missCount: Int
    
    /// 游戏时长（秒）
    var playDuration: TimeInterval
}

// MARK: - 游戏配置管理器
/// 游戏配置管理器
class GameConfigurationManager: GameConfigurationProvider {
    /// 单例实例
    static let shared = GameConfigurationManager()
    
    /// 当前配置
    private var _configuration: GameConfiguration
    
    /// 配置存储键
    private let configurationKey = "com.vortex.game.configuration"
    
    /// 私有初始化方法
    private init() {
        // 尝试从持久化存储加载配置
        if let data = UserDefaults.standard.data(forKey: configurationKey),
           let savedConfig = try? JSONDecoder().decode(GameConfiguration.self, from: data) {
            _configuration = savedConfig
            print("📥 [ConfigurationManager] 已加载保存的配置")
        } else {
            _configuration = GameConfiguration.makeDefault()
            print("🆕 [ConfigurationManager] 使用默认配置")
        }
    }
    
    /// 当前游戏配置
    var currentConfiguration: GameConfiguration {
        return _configuration
    }
    
    /// 更新游戏配置
    func updateConfiguration(_ configuration: GameConfiguration) {
        _configuration = configuration
        saveConfiguration()
        print("💾 [ConfigurationManager] 配置已更新并保存")
    }
    
    /// 保存配置到持久化存储
    private func saveConfiguration() {
        if let data = try? JSONEncoder().encode(_configuration) {
            UserDefaults.standard.set(data, forKey: configurationKey)
            print("✅ [ConfigurationManager] 配置保存成功")
        } else {
            print("❌ [ConfigurationManager] 配置保存失败")
        }
    }
    
    /// 重置为默认配置
    func resetToDefault() {
        _configuration = GameConfiguration.makeDefault()
        saveConfiguration()
        print("🔄 [ConfigurationManager] 已重置为默认配置")
    }
    
    /// 更新难度
    func updateDifficulty(_ difficulty: GameDifficulty) {
        _configuration.difficulty = difficulty
        _configuration.parameters = GameParameters.makeForDifficulty(difficulty)
        saveConfiguration()
        print("🎯 [ConfigurationManager] 难度已更新为: \(difficulty.displayName)")
    }
    
    /// 更新游戏模式
    func updateGameMode(_ mode: GameplayArchetype) {
        _configuration.gameMode = mode
        saveConfiguration()
        print("🎮 [ConfigurationManager] 游戏模式已更新为: \(mode.nomenclature)")
    }
}
