//
//  ScoreBoardView.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 分数显示板组件
class ScoreBoardView: UIView {
    /// 分数标签
    private let scoreLabel = UILabel()
    
    /// 连击标签
    private let comboLabel = UILabel()
    
    /// 倍数标签
    private let multiplierLabel = UILabel()
    
    /// 背景容器
    private let containerView = UIView()
    
    /// 动画协调器
    private let animator = AnimationCoordinatorImpl.shared
    
    /// 当前分数
    private(set) var currentScore: Int = 0
    
    /// 当前连击
    private(set) var currentCombo: Int = 0
    
    // MARK: - 初始化
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// 设置UI
    private func setupUI() {
        // 配置容器
        containerView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        containerView.layer.cornerRadius = 20
        containerView.layer.masksToBounds = true
        containerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(containerView)
        
        // 配置分数标签
        scoreLabel.text = "Score: 0"
        scoreLabel.font = UIFont.boldSystemFont(ofSize: 28)
        scoreLabel.textColor = .white
        scoreLabel.textAlignment = .center
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(scoreLabel)
        
        // 配置连击标签
        comboLabel.text = ""
        comboLabel.font = UIFont.boldSystemFont(ofSize: 20)
        comboLabel.textColor = .systemYellow
        comboLabel.textAlignment = .center
        comboLabel.isHidden = true
        comboLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(comboLabel)
        
        // 配置倍数标签
        multiplierLabel.text = ""
        multiplierLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        multiplierLabel.textColor = .systemOrange
        multiplierLabel.textAlignment = .center
        multiplierLabel.isHidden = true
        multiplierLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(multiplierLabel)
        
        // 布局约束
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            scoreLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            scoreLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            scoreLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            comboLabel.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 4),
            comboLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            comboLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            multiplierLabel.topAnchor.constraint(equalTo: comboLabel.bottomAnchor, constant: 2),
            multiplierLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            multiplierLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            multiplierLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12)
        ])
        
        // 添加发光效果
        layer.shadowColor = UIColor.white.cgColor
        layer.shadowOffset = .zero
        layer.shadowRadius = 10
        layer.shadowOpacity = 0.3
    }
    
    // MARK: - 公共方法
    
    /// 更新分数
    /// - Parameter score: 新分数
    func updateScore(_ score: Int, animated: Bool = true) {
        currentScore = score
        scoreLabel.text = "Score: \(score)"
        
        if animated {
            animator.animatePulse(scoreLabel)
        }
    }
    
    /// 更新连击
    /// - Parameters:
    ///   - combo: 连击数
    ///   - multiplier: 倍数
    func updateCombo(_ combo: Int, multiplier: Double) {
        currentCombo = combo
        
        if combo > 0 {
            comboLabel.text = "COMBO x\(combo)"
            multiplierLabel.text = "Multiplier: \(String(format: "%.1f", multiplier))x"
            
            comboLabel.isHidden = false
            multiplierLabel.isHidden = false
            
            // 根据连击数改变颜色
            if combo >= 10 {
                comboLabel.textColor = .systemRed
            } else if combo >= 5 {
                comboLabel.textColor = .systemOrange
            } else {
                comboLabel.textColor = .systemYellow
            }
            
            animator.animateBounce(comboLabel)
        } else {
            comboLabel.isHidden = true
            multiplierLabel.isHidden = true
        }
    }
    
    /// 重置显示
    func reset() {
        currentScore = 0
        currentCombo = 0
        scoreLabel.text = "Score: 0"
        comboLabel.isHidden = true
        multiplierLabel.isHidden = true
    }
}
