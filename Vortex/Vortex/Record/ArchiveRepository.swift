//
//  ArchiveRepository.swift
//  Vortex
//
//  Created by Zhao on 2025/12/1.
//

import Foundation

class ArchiveRepository {
    static let sharedInstance = ArchiveRepository()
    private let userDefaults = UserDefaults.standard
    private let archiveKey = "mahjongGameArchives"
    
    private init() {}
    
    func preserveGameRecord(_ record: GameArchiveEntry) {
        var existingArchives = retrieveAllRecords()
        existingArchives.insert(record, at: 0)
        
        if let encodedData = try? JSONEncoder().encode(existingArchives) {
            userDefaults.set(encodedData, forKey: archiveKey)
        }
    }
    
    func retrieveAllRecords() -> [GameArchiveEntry] {
        guard let data = userDefaults.data(forKey: archiveKey),
              let archives = try? JSONDecoder().decode([GameArchiveEntry].self, from: data) else {
            return []
        }
        return archives
    }
    
    func eradicateRecord(withIdentifier identifier: String) {
        var existingArchives = retrieveAllRecords()
        existingArchives.removeAll { $0.uniqueIdentifier == identifier }
        
        if let encodedData = try? JSONEncoder().encode(existingArchives) {
            userDefaults.set(encodedData, forKey: archiveKey)
        }
    }
    
    func obliterateAllRecords() {
        userDefaults.removeObject(forKey: archiveKey)
    }
}

