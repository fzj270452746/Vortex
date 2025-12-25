//
//  ScoreBoardView.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 计分板视图 - 显示分数和连击信息
class ScoreBoardView: UIView {
    /// 分数标签
    private let scoreLabel = UILabel()
    
    /// 连击标签
    private let comboLabel = UILabel()
    
    /// 倍数标签
    private let multiplierLabel = UILabel()
    
    /// 背景容器
    private let backgroundContainer = UIView()
    
    /// 动画协调器
    private let animationCoordinator = AnimationCoordinatorImpl.shared
    
    /// 当前分数
    private var currentScore: Int = 0
    
    /// 当前连击
    private var currentCombo: Int = 0
    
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
        // 配置背景
        backgroundContainer.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        backgroundContainer.layer.cornerRadius = 15
        backgroundContainer.layer.masksToBounds = true
        backgroundContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(backgroundContainer)
        
        // 配置分数标签
        scoreLabel.text = "Score: 0"
        scoreLabel.font = UIFont.boldSystemFont(ofSize: 24)
        scoreLabel.textColor = .white
        scoreLabel.textAlignment = .center
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        backgroundContainer.addSubview(scoreLabel)
        
        // 配置连击标签
        comboLabel.text = ""
        comboLabel.font = UIFont.boldSystemFont(ofSize: 18)
        comboLabel.textColor = .systemYellow
        comboLabel.textAlignment = .center
        comboLabel.alpha = 0
        comboLabel.translatesAutoresizingMaskIntoConstraints = false
        backgroundContainer.addSubview(comboLabel)
        
        // 配置倍数标签
        multiplierLabel.text = ""
        multiplierLabel.font = UIFont.systemFont(ofSize: 14)
        multiplierLabel.textColor = .systemOrange
        multiplierLabel.textAlignment = .center
        multiplierLabel.alpha = 0
        multiplierLabel.translatesAutoresizingMaskIntoConstraints = false
        backgroundContainer.addSubview(multiplierLabel)
        
        // 设置约束
        NSLayoutConstraint.activate([
            backgroundContainer.topAnchor.constraint(equalTo: topAnchor),
            backgroundContainer.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundContainer.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundContainer.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            scoreLabel.topAnchor.constraint(equalTo: backgroundContainer.topAnchor, constant: 8),
            scoreLabel.leadingAnchor.constraint(equalTo: backgroundContainer.leadingAnchor, constant: 15),
            scoreLabel.trailingAnchor.constraint(equalTo: backgroundContainer.trailingAnchor, constant: -15),
            
            comboLabel.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 2),
            comboLabel.leadingAnchor.constraint(equalTo: backgroundContainer.leadingAnchor, constant: 15),
            comboLabel.trailingAnchor.constraint(equalTo: backgroundContainer.trailingAnchor, constant: -15),
            
            multiplierLabel.topAnchor.constraint(equalTo: comboLabel.bottomAnchor),
            multiplierLabel.leadingAnchor.constraint(equalTo: backgroundContainer.leadingAnchor, constant: 15),
            multiplierLabel.trailingAnchor.constraint(equalTo: backgroundContainer.trailingAnchor, constant: -15),
            multiplierLabel.bottomAnchor.constraint(equalTo: backgroundContainer.bottomAnchor, constant: -8)
        ])
    }
    
    // MARK: - 公开方法
    
    /// 更新分数
    /// - Parameters:
    ///   - score: 新分数
    ///   - animated: 是否动画
    func updateScore(_ score: Int, animated: Bool = true) {
        currentScore = score
        scoreLabel.text = "Score: \(score)"
        
        if animated {
            animationCoordinator.animateBounce(scoreLabel)
        }
    }
    
    /// 更新连击
    /// - Parameters:
    ///   - combo: 连击数
    ///   - multiplier: 倍数
    func updateCombo(_ combo: Int, multiplier: Double) {
        currentCombo = combo
        
        if combo > 0 {
            comboLabel.text = "Combo: \(combo)x"
            multiplierLabel.text = "×\(String(format: "%.1f", multiplier))"
            
            // 显示连击信息
            UIView.animate(withDuration: 0.2) {
                self.comboLabel.alpha = 1
                self.multiplierLabel.alpha = 1
            }
            
            // 连击数量越高，颜色越鲜艳
            if combo >= 10 {
                comboLabel.textColor = .systemRed
            } else if combo >= 5 {
                comboLabel.textColor = .systemOrange
            } else {
                comboLabel.textColor = .systemYellow
            }
            
            // 动画效果
            animationCoordinator.animateBounce(comboLabel)
        } else {
            // 隐藏连击信息
            UIView.animate(withDuration: 0.2) {
                self.comboLabel.alpha = 0
                self.multiplierLabel.alpha = 0
            }
        }
    }
    
    /// 重置显示
    func reset() {
        currentScore = 0
        currentCombo = 0
        scoreLabel.text = "Score: 0"
        comboLabel.text = ""
        multiplierLabel.text = ""
        comboLabel.alpha = 0
        multiplierLabel.alpha = 0
    }
    
    /// 应用主题
    /// - Parameter theme: 游戏主题
    func applyTheme(_ theme: GameTheme) {
        backgroundContainer.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        scoreLabel.textColor = theme.textColor.toUIColor
    }
}
