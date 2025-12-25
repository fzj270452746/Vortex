//
//  ServiceLocator.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation

/// 服务定位器 - 用于管理和提供全局服务实例
class ServiceLocator {
    /// 单例实例
    static let shared = ServiceLocator()
    
    /// 服务容器
    private var services: [String: Any] = [:]
    
    /// 私有初始化方法，确保单例模式
    private init() {
        registerDefaultServices()
    }
    
    /// 注册默认服务
    private func registerDefaultServices() {
        print("📦 [ServiceLocator] 初始化默认服务...")
        
        // 注册配置管理器
        register(GameConfigurationManager.shared as GameConfigurationProvider)
        
        // 注册数据持久化服务
        register(UserDefaultsPersistenceService.shared as DataPersistenceService)
        
        // 注册音频服务
        register(AudioManager.shared as AudioService)
        
        // 注册触觉反馈服务
        register(HapticManager.shared as HapticFeedbackService)
        
        // 注册成就服务
        register(AchievementManager.shared as AchievementService)
        
        // 注册统计服务
        register(StatisticsManager.shared as StatisticsService)
        
        // 注册主题服务
        register(ThemeManager.shared as ThemeService)
        
        print("✅ [ServiceLocator] 默认服务注册完成")
    }
    
    /// 注册服务
    /// - Parameter service: 要注册的服务实例
    func register<T>(_ service: T) {
        let key = String(describing: T.self)
        services[key] = service
        print("📝 [ServiceLocator] 注册服务: \(key)")
    }
    
    /// 注册服务（带自定义键）
    /// - Parameters:
    ///   - service: 要注册的服务实例
    ///   - key: 自定义键
    func register<T>(_ service: T, forKey key: String) {
        services[key] = service
        print("📝 [ServiceLocator] 注册服务: \(key)")
    }
    
    /// 解析服务
    /// - Returns: 服务实例
    func resolve<T>() -> T? {
        let key = String(describing: T.self)
        let service = services[key] as? T
        
        if service == nil {
            print("⚠️ [ServiceLocator] 未找到服务: \(key)")
        }
        
        return service
    }
    
    /// 解析服务（带自定义键）
    /// - Parameter key: 自定义键
    /// - Returns: 服务实例
    func resolve<T>(forKey key: String) -> T? {
        let service = services[key] as? T
        
        if service == nil {
            print("⚠️ [ServiceLocator] 未找到服务: \(key)")
        }
        
        return service
    }
    
    /// 取消注册服务
    /// - Parameter type: 服务类型
    func unregister<T>(_ type: T.Type) {
        let key = String(describing: type)
        services.removeValue(forKey: key)
        print("🗑️ [ServiceLocator] 取消注册服务: \(key)")
    }
    
    /// 取消注册所有服务
    func unregisterAll() {
        services.removeAll()
        print("🗑️ [ServiceLocator] 取消注册所有服务")
    }
    
    /// 检查服务是否已注册
    /// - Parameter type: 服务类型
    /// - Returns: 是否已注册
    func isRegistered<T>(_ type: T.Type) -> Bool {
        let key = String(describing: type)
        return services[key] != nil
    }
}

// MARK: - 便捷访问扩展
extension ServiceLocator {
    /// 获取配置管理器
    var configurationManager: GameConfigurationProvider? {
        return resolve()
    }
    
    /// 获取数据持久化服务
    var persistenceService: DataPersistenceService? {
        return resolve()
    }
    
    /// 获取音频服务
    var audioService: AudioService? {
        return resolve()
    }
    
    /// 获取触觉反馈服务
    var hapticService: HapticFeedbackService? {
        return resolve()
    }
    
    /// 获取成就服务
    var achievementService: AchievementService? {
        return resolve()
    }
    
    /// 获取统计服务
    var statisticsService: StatisticsService? {
        return resolve()
    }
    
    /// 获取主题服务
    var themeService: ThemeService? {
        return resolve()
    }
}
