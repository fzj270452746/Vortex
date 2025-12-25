//
//  UserDefaultsPersistenceService.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation

/// UserDefaults持久化服务
class UserDefaultsPersistenceService: DataPersistenceService {
    /// 单例实例
    static let shared = UserDefaultsPersistenceService()
    
    /// UserDefaults实例
    private let userDefaults: UserDefaults
    
    /// 错误类型
    enum PersistenceError: Error {
        case encodingFailed
        case decodingFailed
        case dataNotFound
    }
    
    /// 私有初始化方法
    private init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        print("💾 [PersistenceService] 初始化")
    }
    
    // MARK: - DataPersistenceService
    
    /// 保存数据
    func save<T: Codable>(_ data: T, forKey key: String) throws {
        do {
            let encodedData = try JSONEncoder().encode(data)
            userDefaults.set(encodedData, forKey: key)
            print("✅ [PersistenceService] 保存成功 - Key: \(key)")
        } catch {
            print("❌ [PersistenceService] 保存失败 - Key: \(key), Error: \(error)")
            throw PersistenceError.encodingFailed
        }
    }
    
    /// 加载数据
    func load<T: Codable>(forKey key: String) throws -> T? {
        guard let data = userDefaults.data(forKey: key) else {
            print("⚠️ [PersistenceService] 数据不存在 - Key: \(key)")
            return nil
        }
        
        do {
            let decodedData = try JSONDecoder().decode(T.self, from: data)
            print("✅ [PersistenceService] 加载成功 - Key: \(key)")
            return decodedData
        } catch {
            print("❌ [PersistenceService] 加载失败 - Key: \(key), Error: \(error)")
            throw PersistenceError.decodingFailed
        }
    }
    
    /// 删除数据
    func delete(forKey key: String) throws {
        userDefaults.removeObject(forKey: key)
        print("🗑️ [PersistenceService] 删除成功 - Key: \(key)")
    }
    
    // MARK: - 额外方法
    
    /// 检查键是否存在
    func exists(forKey key: String) -> Bool {
        return userDefaults.object(forKey: key) != nil
    }
    
    /// 清除所有数据
    func clearAll() {
        if let bundleIdentifier = Bundle.main.bundleIdentifier {
            userDefaults.removePersistentDomain(forName: bundleIdentifier)
            print("🗑️ [PersistenceService] 清除所有数据")
        }
    }
    
    /// 同步数据
    func synchronize() {
        userDefaults.synchronize()
        print("🔄 [PersistenceService] 数据同步完成")
    }
}
