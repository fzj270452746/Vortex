//
//  BoundaryLineView.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 分界线视图 - 显示游戏的危险线
class BoundaryLineView: UIView {
    /// 渐变层
    private let gradientLayer = CAGradientLayer()
    
    /// 脉冲动画层
    private let pulseLayer = CALayer()
    
    /// 是否正在脉冲
    private var isPulsing = false
    
    // MARK: - 初始化
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    /// 设置UI
    private func setupUI() {
        // 配置渐变层
        gradientLayer.colors = [
            UIColor.systemYellow.withAlphaComponent(0.8).cgColor,
            UIColor.systemOrange.withAlphaComponent(0.8).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.addSublayer(gradientLayer)
        
        // 配置脉冲层
        pulseLayer.backgroundColor = UIColor.white.cgColor
        pulseLayer.opacity = 0
        layer.addSublayer(pulseLayer)
        
        // 添加发光效果
        layer.shadowColor = UIColor.systemYellow.cgColor
        layer.shadowOffset = .zero
        layer.shadowRadius = 5
        layer.shadowOpacity = 0.8
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        pulseLayer.frame = bounds
    }
    
    // MARK: - 公开方法
    
    /// 开始脉冲动画
    func startPulsing() {
        guard !isPulsing else { return }
        isPulsing = true
        
        let pulseAnimation = CABasicAnimation(keyPath: "opacity")
        pulseAnimation.fromValue = 0.0
        pulseAnimation.toValue = 0.5
        pulseAnimation.duration = 0.8
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        
        pulseLayer.add(pulseAnimation, forKey: "pulse")
    }
    
    /// 停止脉冲动画
    func stopPulsing() {
        isPulsing = false
        pulseLayer.removeAllAnimations()
    }
    
    /// 设置危险模式（麻将接近时）
    func setDangerMode(_ enabled: Bool) {
        if enabled {
            // 变红色并加快脉冲
            gradientLayer.colors = [
                UIColor.systemRed.withAlphaComponent(0.9).cgColor,
                UIColor.systemOrange.withAlphaComponent(0.9).cgColor
            ]
            
            layer.shadowColor = UIColor.systemRed.cgColor
            layer.shadowRadius = 8
            
            startPulsing()
        } else {
            // 恢复正常颜色
            gradientLayer.colors = [
                UIColor.systemYellow.withAlphaComponent(0.8).cgColor,
                UIColor.systemOrange.withAlphaComponent(0.8).cgColor
            ]
            
            layer.shadowColor = UIColor.systemYellow.cgColor
            layer.shadowRadius = 5
            
            stopPulsing()
        }
    }
    
    /// 应用主题
    func applyTheme(_ theme: GameTheme) {
        gradientLayer.colors = [
            theme.accentColor.toUIColor.withAlphaComponent(0.8).cgColor,
            theme.accentColor.toUIColor.withAlphaComponent(0.6).cgColor
        ]
    }
}
