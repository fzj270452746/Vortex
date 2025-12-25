//
//  HapticManager.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import UIKit

/// 触觉反馈管理器
class HapticManager: HapticFeedbackService {
    /// 单例实例
    static let shared = HapticManager()
    
    /// 是否启用触觉反馈
    private var isEnabled: Bool = true
    
    /// 触觉反馈生成器
    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGenerator = UINotificationFeedbackGenerator()
    private let selectionGenerator = UISelectionFeedbackGenerator()
    
    /// 私有初始化方法
    private init() {
        print("📳 [HapticManager] 初始化")
        loadSettings()
        prepareGenerators()
    }
    
    /// 加载设置
    private func loadSettings() {
        let config = GameConfigurationManager.shared.currentConfiguration
        isEnabled = config.audioSettings.hapticFeedbackEnabled
        print("📥 [HapticManager] 触觉反馈: \(isEnabled ? "启用" : "禁用")")
    }
    
    /// 准备生成器
    private func prepareGenerators() {
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        notificationGenerator.prepare()
        selectionGenerator.prepare()
    }
    
    // MARK: - HapticFeedbackService
    
    /// 触发触觉反馈
    func trigger(_ type: HapticFeedbackType) {
        guard isEnabled else { return }
        
        print("📳 [HapticManager] 触发: \(type)")
        
        switch type {
        case .light:
            impactLight.impactOccurred()
            
        case .medium:
            impactMedium.impactOccurred()
            
        case .heavy:
            impactHeavy.impactOccurred()
            
        case .success:
            notificationGenerator.notificationOccurred(.success)
            
        case .warning:
            notificationGenerator.notificationOccurred(.warning)
            
        case .error:
            notificationGenerator.notificationOccurred(.error)
            
        case .selection:
            selectionGenerator.selectionChanged()
        }
        
        // 重新准备生成器以优化下次触发
        prepareGenerators()
    }
    
    // MARK: - 额外方法
    
    /// 启用/禁用触觉反馈
    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        print("📳 [HapticManager] 触觉反馈\(enabled ? "启用" : "禁用")")
    }
}
