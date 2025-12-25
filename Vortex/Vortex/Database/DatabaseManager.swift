//
//  DatabaseManager.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation

/// 数据库管理器 - 负责管理所有数据存储
class DatabaseManager {
    /// 单例实例
    static let shared = DatabaseManager()
    
    /// 持久化服务
    private let persistenceService: DataPersistenceService
    
    /// 数据库版本
    private let currentVersion = 1
    
    /// 版本键
    private let versionKey = "com.vortex.database.version"
    
    /// 私有初始化方法
    private init() {
        self.persistenceService = UserDefaultsPersistenceService.shared
        print("🗄️ [DatabaseManager] 初始化")
        checkAndMigrateDatabase()
    }
    
    /// 检查并迁移数据库
    private func checkAndMigrateDatabase() {
        let savedVersion: Int? = try? persistenceService.load(forKey: versionKey)
        let version = savedVersion ?? 0
        
        if version < currentVersion {
            print("📦 [DatabaseManager] 需要迁移数据库: v\(version) -> v\(currentVersion)")
            migrateDatabase(from: version, to: currentVersion)
            
            // 保存新版本
            try? persistenceService.save(currentVersion, forKey: versionKey)
        } else {
            print("✅ [DatabaseManager] 数据库版本正常: v\(currentVersion)")
        }
    }
    
    /// 迁移数据库
    private func migrateDatabase(from oldVersion: Int, to newVersion: Int) {
        print("🔄 [DatabaseManager] 开始迁移...")
        
        for version in (oldVersion + 1)...newVersion {
            switch version {
            case 1:
                migrateToV1()
            default:
                break
            }
        }
        
        print("✅ [DatabaseManager] 迁移完成")
    }
    
    /// 迁移到版本1
    private func migrateToV1() {
        print("📦 [DatabaseManager] 迁移到 v1")
        // 初始化默认数据
        initializeDefaultData()
    }
    
    /// 初始化默认数据
    private func initializeDefaultData() {
        // 初始化配置
        if !persistenceService.exists(forKey: "com.vortex.game.configuration") {
            let config = GameConfiguration.makeDefault()
            try? persistenceService.save(config, forKey: "com.vortex.game.configuration")
            print("📝 [DatabaseManager] 初始化默认配置")
        }
        
        // 初始化统计
        if !persistenceService.exists(forKey: "com.vortex.statistics") {
            let stats = GameStatistics.makeDefault()
            try? persistenceService.save(stats, forKey: "com.vortex.statistics")
            print("📝 [DatabaseManager] 初始化默认统计")
        }
    }
    
    // MARK: - 备份与恢复
    
    /// 备份所有数据
    func backupAllData() -> [String: Data]? {
        var backup: [String: Data] = [:]
        
        let keys = [
            "com.vortex.game.configuration",
            "com.vortex.statistics",
            "com.vortex.achievements",
            "com.vortex.themes",
            "mahjongGameArchives"
        ]
        
        for key in keys {
            if let data = UserDefaults.standard.data(forKey: key) {
                backup[key] = data
            }
        }
        
        print("💾 [DatabaseManager] 备份完成 - 项目数: \(backup.count)")
        return backup.isEmpty ? nil : backup
    }
    
    /// 恢复数据
    func restoreData(from backup: [String: Data]) {
        for (key, data) in backup {
            UserDefaults.standard.set(data, forKey: key)
        }
        
        UserDefaults.standard.synchronize()
        print("♻️ [DatabaseManager] 恢复完成 - 项目数: \(backup.count)")
    }
    
    /// 导出数据为JSON
    func exportDataAsJSON() -> String? {
        guard let backup = backupAllData() else { return nil }
        
        var jsonDict: [String: String] = [:]
        for (key, data) in backup {
            if let jsonString = String(data: data, encoding: .utf8) {
                jsonDict[key] = jsonString
            }
        }
        
        if let jsonData = try? JSONSerialization.data(withJSONObject: jsonDict, options: .prettyPrinted),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            print("📤 [DatabaseManager] 数据导出成功")
            return jsonString
        }
        
        print("❌ [DatabaseManager] 数据导出失败")
        return nil
    }
    
    /// 从JSON导入数据
    func importDataFromJSON(_ jsonString: String) -> Bool {
        guard let jsonData = jsonString.data(using: .utf8),
              let jsonDict = try? JSONSerialization.jsonObject(with: jsonData) as? [String: String] else {
            print("❌ [DatabaseManager] JSON解析失败")
            return false
        }
        
        var backup: [String: Data] = [:]
        for (key, value) in jsonDict {
            if let data = value.data(using: .utf8) {
                backup[key] = data
            }
        }
        
        restoreData(from: backup)
        print("📥 [DatabaseManager] 数据导入成功")
        return true
    }
    
    /// 清除所有数据
    func clearAllData() {
        let keys = [
            "com.vortex.game.configuration",
            "com.vortex.statistics",
            "com.vortex.achievements",
            "com.vortex.themes",
            "com.vortex.currentTheme",
            "mahjongGameArchives"
        ]
        
        for key in keys {
            try? persistenceService.delete(forKey: key)
        }
        
        print("🗑️ [DatabaseManager] 所有数据已清除")
        
        // 重新初始化默认数据
        initializeDefaultData()
    }
    
    /// 获取数据库大小（字节）
    func getDatabaseSize() -> Int {
        var totalSize = 0
        
        let keys = [
            "com.vortex.game.configuration",
            "com.vortex.statistics",
            "com.vortex.achievements",
            "com.vortex.themes",
            "mahjongGameArchives"
        ]
        
        for key in keys {
            if let data = UserDefaults.standard.data(forKey: key) {
                totalSize += data.count
            }
        }
        
        return totalSize
    }
    
    /// 获取格式化的数据库大小
    func getFormattedDatabaseSize() -> String {
        let bytes = getDatabaseSize()
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }
}

// MARK: - UserDefaults扩展
extension UserDefaults {
    /// 检查键是否存在
    func exists(forKey key: String) -> Bool {
        return object(forKey: key) != nil
    }
}
