//
//  GameTypes.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import UIKit

// MARK: - 音效类型
/// 音效类型
enum SoundEffect: String {
    case tileElimination    // 麻将消除
    case buttonTap          // 按钮点击
    case gameOver           // 游戏结束
    case achievement        // 成就解锁
    case combo              // 连击
    case powerUp            // 能量道具
    case warning            // 警告音
    case success            // 成功音
}

// MARK: - 背景音乐类型
/// 背景音乐类型
enum BackgroundMusic: String {
    case menu               // 菜单音乐
    case gameplay           // 游戏音乐
    case gameOver           // 游戏结束音乐
}

// MARK: - 触觉反馈类型
/// 触觉反馈类型
enum HapticFeedbackType {
    case light              // 轻微反馈
    case medium             // 中等反馈
    case heavy              // 强烈反馈
    case success            // 成功反馈
    case warning            // 警告反馈
    case error              // 错误反馈
    case selection          // 选择反馈
}

// MARK: - 粒子效果类型
/// 粒子效果类型
enum ParticleEffectType {
    case tileElimination    // 麻将消除
    case scoreIncrease      // 分数增加
    case combo              // 连击
    case achievement        // 成就解锁
    case gameOver           // 游戏结束
    case powerUp            // 能量道具激活
}

// MARK: - 游戏事件
/// 游戏事件
enum GameEvent {
    case gameStarted(mode: GameplayArchetype, difficulty: GameDifficulty)
    case gameEnded(score: Int, duration: TimeInterval)
    case tileEliminated(value: Int, count: Int)
    case tileMissed(value: Int)
    case comboAchieved(count: Int)
    case achievementUnlocked(achievement: Achievement)
    case highScoreAchieved(score: Int)
    case difficultyChanged(from: GameDifficulty, to: GameDifficulty)
}

// MARK: - 成就条件
/// 成就条件
enum AchievementCondition {
    case scoreReached(Int)              // 达到指定分数
    case gamesPlayed(Int)               // 游戏场次
    case comboAchieved(Int)             // 达到连击数
    case perfectGame                    // 完美游戏（无失误）
    case speedRun(TimeInterval)         // 快速通关
    case modeCompleted(GameplayArchetype)  // 完成特定模式
    case difficultyBeaten(GameDifficulty)  // 击败特定难度
}

// MARK: - 成就结构
/// 成就
struct Achievement: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let iconName: String
    let points: Int
    var isUnlocked: Bool
    var unlockedDate: Date?
    let condition: String  // 存储条件的字符串表示
    
    /// 创建成就
    static func make(
        id: String,
        title: String,
        description: String,
        iconName: String,
        points: Int,
        condition: String
    ) -> Achievement {
        return Achievement(
            id: id,
            title: title,
            description: description,
            iconName: iconName,
            points: points,
            isUnlocked: false,
            unlockedDate: nil,
            condition: condition
        )
    }
}

// MARK: - 游戏统计
/// 游戏统计数据
struct GameStatistics: Codable {
    /// 总游戏次数
    var totalGamesPlayed: Int = 0
    
    /// 总游戏时长（秒）
    var totalPlayTime: TimeInterval = 0
    
    /// 总分数
    var totalScore: Int = 0
    
    /// 最高分
    var highestScore: Int = 0
    
    /// 最高连击
    var highestCombo: Int = 0
    
    /// 消除的麻将总数
    var totalTilesEliminated: Int = 0
    
    /// 失误总数
    var totalMisses: Int = 0
    
    /// 各模式游戏次数
    var gamesByMode: [String: Int] = [:]
    
    /// 各难度游戏次数
    var gamesByDifficulty: [String: Int] = 0
    
    /// 解锁的成就数
    var achievementsUnlocked: Int = 0
    
    /// 完美游戏次数
    var perfectGames: Int = 0
    
    /// 平均分数
    var averageScore: Double {
        return totalGamesPlayed > 0 ? Double(totalScore) / Double(totalGamesPlayed) : 0
    }
    
    /// 准确率
    var accuracy: Double {
        let total = totalTilesEliminated + totalMisses
        return total > 0 ? Double(totalTilesEliminated) / Double(total) * 100 : 0
    }
    
    /// 创建默认统计
    static func makeDefault() -> GameStatistics {
        return GameStatistics()
    }
}

// MARK: - 游戏主题
/// 游戏主题
struct GameTheme: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    
    /// 背景图片名称
    let backgroundImageName: String
    
    /// 背景遮罩透明度
    let backgroundOverlayAlpha: CGFloat
    
    /// 主色调
    let primaryColor: ColorData
    
    /// 次色调
    let secondaryColor: ColorData
    
    /// 强调色
    let accentColor: ColorData
    
    /// 文字颜色
    let textColor: ColorData
    
    /// 是否已解锁
    var isUnlocked: Bool
    
    /// 创建默认主题
    static func makeDefault() -> GameTheme {
        return GameTheme(
            id: "default",
            name: "Classic",
            description: "Classic vortex theme",
            backgroundImageName: "vortexiofImage",
            backgroundOverlayAlpha: 0.3,
            primaryColor: ColorData(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0),
            secondaryColor: ColorData(red: 0.4, green: 0.3, blue: 0.9, alpha: 1.0),
            accentColor: ColorData(red: 1.0, green: 0.7, blue: 0.3, alpha: 1.0),
            textColor: ColorData(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0),
            isUnlocked: true
        )
    }
}

// MARK: - 颜色数据
/// 颜色数据（用于Codable）
struct ColorData: Codable {
    let red: CGFloat
    let green: CGFloat
    let blue: CGFloat
    let alpha: CGFloat
    
    /// 转换为UIColor
    var toUIColor: UIColor {
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
    
    /// 从UIColor创建
    static func from(_ color: UIColor) -> ColorData {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return ColorData(red: r, green: g, blue: b, alpha: a)
    }
}

// MARK: - 连击数据
/// 连击数据
struct ComboData {
    /// 当前连击数
    var currentCombo: Int = 0
    
    /// 最高连击数
    var maxCombo: Int = 0
    
    /// 连击开始时间
    var comboStartTime: Date?
    
    /// 连击倍数
    var multiplier: Double {
        switch currentCombo {
        case 0...2:
            return 1.0
        case 3...5:
            return 1.5
        case 6...9:
            return 2.0
        case 10...14:
            return 2.5
        case 15...19:
            return 3.0
        default:
            return 3.5
        }
    }
    
    /// 增加连击
    mutating func increment() {
        currentCombo += 1
        if currentCombo > maxCombo {
            maxCombo = currentCombo
        }
        if comboStartTime == nil {
            comboStartTime = Date()
        }
    }
    
    /// 重置连击
    mutating func reset() {
        currentCombo = 0
        comboStartTime = nil
    }
}

// MARK: - 能量道具类型
/// 能量道具类型
enum PowerUpType: String {
    case slowMotion         // 慢动作
    case clearScreen        // 清屏
    case doubleScore        // 双倍分数
    case shield             // 护盾
    case timeFreeze         // 时间冻结
    
    /// 道具名称
    var displayName: String {
        switch self {
        case .slowMotion: return "Slow Motion"
        case .clearScreen: return "Clear Screen"
        case .doubleScore: return "Double Score"
        case .shield: return "Shield"
        case .timeFreeze: return "Time Freeze"
        }
    }
    
    /// 道具描述
    var description: String {
        switch self {
        case .slowMotion: return "Slow down tile falling speed"
        case .clearScreen: return "Clear all tiles on screen"
        case .doubleScore: return "Double score for limited time"
        case .shield: return "Protect from one game over"
        case .timeFreeze: return "Freeze tiles temporarily"
        }
    }
    
    /// 持续时间（秒）
    var duration: TimeInterval {
        switch self {
        case .slowMotion: return 10.0
        case .clearScreen: return 0.0  // 即时效果
        case .doubleScore: return 15.0
        case .shield: return 0.0  // 持续到触发
        case .timeFreeze: return 5.0
        }
    }
}

// MARK: - 能量道具
/// 能量道具
struct PowerUp {
    let type: PowerUpType
    var isActive: Bool = false
    var activationTime: Date?
    
    /// 检查是否已过期
    func isExpired() -> Bool {
        guard let activationTime = activationTime, isActive else {
            return false
        }
        let elapsed = Date().timeIntervalSince(activationTime)
        return elapsed >= type.duration
    }
}
