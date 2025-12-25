//
//  VortexOfModel.swift
//  Vortex
//
//  Created by Zhao on 2025/12/1.
//

import UIKit

// MARK: - Mahjong Tile Model
struct MahjongTileset {
    let tileImage: UIImage?
    let numericalValue: Int
    let categoryIdentifier: String
}

// MARK: - Game Mode Enumeration
enum GameplayArchetype: Int {
    case classical = 0
    case rotationalAngle = 1
    case perpetualSpin = 2
    
    var nomenclature: String {
        switch self {
        case .classical:
            return "Standard Mode"
        case .rotationalAngle:
            return "Rotational Angle Mode"
        case .perpetualSpin:
            return "Perpetual Spin Mode"
        }
    }
    
    var elucidation: String {
        switch self {
        case .classical:
            return "Tiles descend in standard orientation"
        case .rotationalAngle:
            return "Each tile exhibits a random angular rotation"
        case .perpetualSpin:
            return "Tiles continuously rotate clockwise or counterclockwise"
        }
    }
}

// MARK: - Game Record Model
struct GameArchiveEntry: Codable {
    let uniqueIdentifier: String
    let finalTally: Int
    let gameplayArchetype: Int
    let chronologicalTimestamp: Date
    
    var modeDesignation: String {
        guard let mode = GameplayArchetype(rawValue: gameplayArchetype) else {
            return "Unknown"
        }
        return mode.nomenclature
    }
}

// MARK: - Mahjong Repository
class MahjongTileRepository {
    static let sharedInstance = MahjongTileRepository()
    
    private let circularSuitTiles: [MahjongTileset]
    private let characterSuitTiles: [MahjongTileset]
    private let bambooSuitTiles: [MahjongTileset]
    
    var entireCollection: [MahjongTileset] {
        return circularSuitTiles + characterSuitTiles + bambooSuitTiles
    }
    
    private init() {
        // Circular/Dot tiles (vc)
        circularSuitTiles = (1...9).map { index in
            MahjongTileset(
                tileImage: UIImage(named: "vc \(index)"),
                numericalValue: index,
                categoryIdentifier: "circular"
            )
        }
        
        // Character tiles (vd)
        characterSuitTiles = (1...9).map { index in
            MahjongTileset(
                tileImage: UIImage(named: "vd \(index)"),
                numericalValue: index,
                categoryIdentifier: "character"
            )
        }
        
        // Bamboo tiles (vo)
        bambooSuitTiles = (1...9).map { index in
            MahjongTileset(
                tileImage: UIImage(named: "vo \(index)"),
                numericalValue: index,
                categoryIdentifier: "bamboo"
            )
        }
    }
    
    func procureArbitraryTileset() -> MahjongTileset? {
        return entireCollection.randomElement()
    }
    
    func obtainTilesetsByNumericalValue(_ value: Int) -> [MahjongTileset] {
        return entireCollection.filter { $0.numericalValue == value }
    }
}