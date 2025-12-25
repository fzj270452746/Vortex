//
//  ThemeManager.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import UIKit

/// 主题管理器 - 负责管理游戏主题
class ThemeManager: ThemeService {
    /// 单例实例
    static let shared = ThemeManager()
    
    /// 所有主题
    private var themes: [GameTheme] = []
    
    /// 当前主题
    private(set) var currentTheme: GameTheme
    
    /// 持久化服务
    private let persistenceService: DataPersistenceService?
    
    /// 存储键
    private let themesKey = "com.vortex.themes"
    private let currentThemeKey = "com.vortex.currentTheme"
    
    /// 主题变更回调
    var onThemeChanged: ((GameTheme) -> Void)?
    
    /// 私有初始化方法
    private init() {
        self.persistenceService = ServiceLocator.shared.persistenceService
        
        // 加载主题
        if let savedThemes: [GameTheme] = try? persistenceService?.load(forKey: themesKey) ?? nil {
            self.themes = savedThemes
        } else {
            self.themes = createDefaultThemes()
            saveThemes()
        }
        
        // 加载当前主题
        if let savedThemeId: String = try? persistenceService?.load(forKey: currentThemeKey) ?? nil,
           let theme = themes.first(where: { $0.id == savedThemeId }) {
            self.currentTheme = theme
        } else {
            self.currentTheme = themes.first ?? GameTheme.makeDefault()
        }
        
        print("🎨 [ThemeManager] 初始化 - 当前主题: \(currentTheme.name)")
    }
    
    /// 创建默认主题
    private func createDefaultThemes() -> [GameTheme] {
        return [
            // 经典主题
            GameTheme(
                id: "classic",
                name: "Classic Vortex",
                description: "The original vortex theme",
                backgroundImageName: "vortexiofImage",
                backgroundOverlayAlpha: 0.3,
                primaryColor: ColorData(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0),
                secondaryColor: ColorData(red: 0.4, green: 0.3, blue: 0.9, alpha: 1.0),
                accentColor: ColorData(red: 1.0, green: 0.7, blue: 0.3, alpha: 1.0),
                textColor: ColorData(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0),
                isUnlocked: true
            ),
            
            // 暗夜主题
            GameTheme(
                id: "dark",
                name: "Dark Night",
                description: "Deep and mysterious theme",
                backgroundImageName: "vortexiofImage",
                backgroundOverlayAlpha: 0.6,
                primaryColor: ColorData(red: 0.15, green: 0.15, blue: 0.2, alpha: 1.0),
                secondaryColor: ColorData(red: 0.25, green: 0.25, blue: 0.3, alpha: 1.0),
                accentColor: ColorData(red: 0.6, green: 0.4, blue: 0.8, alpha: 1.0),
                textColor: ColorData(red: 0.95, green: 0.95, blue: 0.95, alpha: 1.0),
                isUnlocked: true
            ),
            
            // 火焰主题
            GameTheme(
                id: "fire",
                name: "Blazing Fire",
                description: "Hot and energetic theme",
                backgroundImageName: "vortexiofImage",
                backgroundOverlayAlpha: 0.4,
                primaryColor: ColorData(red: 1.0, green: 0.3, blue: 0.2, alpha: 1.0),
                secondaryColor: ColorData(red: 1.0, green: 0.6, blue: 0.0, alpha: 1.0),
                accentColor: ColorData(red: 1.0, green: 0.9, blue: 0.2, alpha: 1.0),
                textColor: ColorData(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0),
                isUnlocked: false
            ),
            
            // 海洋主题
            GameTheme(
                id: "ocean",
                name: "Deep Ocean",
                description: "Cool and calm theme",
                backgroundImageName: "vortexiofImage",
                backgroundOverlayAlpha: 0.35,
                primaryColor: ColorData(red: 0.1, green: 0.5, blue: 0.7, alpha: 1.0),
                secondaryColor: ColorData(red: 0.2, green: 0.7, blue: 0.8, alpha: 1.0),
                accentColor: ColorData(red: 0.3, green: 0.9, blue: 0.9, alpha: 1.0),
                textColor: ColorData(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0),
                isUnlocked: false
            ),
            
            // 森林主题
            GameTheme(
                id: "forest",
                name: "Mystic Forest",
                description: "Natural and peaceful theme",
                backgroundImageName: "vortexiofImage",
                backgroundOverlayAlpha: 0.35,
                primaryColor: ColorData(red: 0.2, green: 0.6, blue: 0.3, alpha: 1.0),
                secondaryColor: ColorData(red: 0.4, green: 0.7, blue: 0.2, alpha: 1.0),
                accentColor: ColorData(red: 0.8, green: 0.9, blue: 0.3, alpha: 1.0),
                textColor: ColorData(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0),
                isUnlocked: false
            ),
            
            // 紫罗兰主题
            GameTheme(
                id: "violet",
                name: "Violet Dreams",
                description: "Elegant and dreamy theme",
                backgroundImageName: "vortexiofImage",
                backgroundOverlayAlpha: 0.35,
                primaryColor: ColorData(red: 0.5, green: 0.2, blue: 0.7, alpha: 1.0),
                secondaryColor: ColorData(red: 0.7, green: 0.3, blue: 0.8, alpha: 1.0),
                accentColor: ColorData(red: 1.0, green: 0.5, blue: 0.9, alpha: 1.0),
                textColor: ColorData(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0),
                isUnlocked: false
            )
        ]
    }
    
    /// 保存主题
    private func saveThemes() {
        do {
            try persistenceService?.save(themes, forKey: themesKey)
        } catch {
            print("❌ [ThemeManager] 主题保存失败: \(error)")
        }
    }
    
    /// 保存当前主题
    private func saveCurrentTheme() {
        do {
            try persistenceService?.save(currentTheme.id, forKey: currentThemeKey)
        } catch {
            print("❌ [ThemeManager] 当前主题保存失败: \(error)")
        }
    }
    
    // MARK: - ThemeService
    
    /// 应用主题
    func applyTheme(_ theme: GameTheme) {
        guard theme.isUnlocked else {
            print("⚠️ [ThemeManager] 主题未解锁: \(theme.name)")
            return
        }
        
        currentTheme = theme
        saveCurrentTheme()
        
        print("🎨 [ThemeManager] 应用主题: \(theme.name)")
        
        // 更新主题列表
        if let index = themes.firstIndex(where: { $0.id == theme.id }) {
            themes[index] = theme
            saveThemes()
        }
        
        // 触发回调
        onThemeChanged?(theme)
    }
    
    /// 获取所有可用主题
    func getAllThemes() -> [GameTheme] {
        return themes
    }
    
    // MARK: - 额外方法
    
    /// 解锁主题
    func unlockTheme(withId id: String) {
        guard let index = themes.firstIndex(where: { $0.id == id }) else {
            print("⚠️ [ThemeManager] 主题不存在: \(id)")
            return
        }
        
        themes[index].isUnlocked = true
        saveThemes()
        
        print("🔓 [ThemeManager] 主题已解锁: \(themes[index].name)")
    }
    
    /// 获取已解锁主题
    func getUnlockedThemes() -> [GameTheme] {
        return themes.filter { $0.isUnlocked }
    }
    
    /// 获取主题颜色
    func getPrimaryColor() -> UIColor {
        return currentTheme.primaryColor.toUIColor
    }
    
    func getSecondaryColor() -> UIColor {
        return currentTheme.secondaryColor.toUIColor
    }
    
    func getAccentColor() -> UIColor {
        return currentTheme.accentColor.toUIColor
    }
    
    func getTextColor() -> UIColor {
        return currentTheme.textColor.toUIColor
    }
}
