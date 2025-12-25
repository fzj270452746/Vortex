//
//  GameHeaderView.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 游戏头部视图 - 包含返回按钮和计分板
class GameHeaderView: UIView {
    /// 返回按钮
    private let backButton = NavigationalRetreatButton()
    
    /// 计分板
    private let scoreBoard = ScoreBoardView()
    
    /// 暂停按钮
    private let pauseButton = UIButton(type: .system)
    
    /// 返回按钮点击回调
    var onBackButtonTapped: (() -> Void)?
    
    /// 暂停按钮点击回调
    var onPauseButtonTapped: (() -> Void)?
    
    /// 是否暂停状态
    private var isPaused = false
    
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
        // 配置返回按钮
        backButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(backButton)
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        
        // 配置暂停按钮
        pauseButton.translatesAutoresizingMaskIntoConstraints = false
        pauseButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
        pauseButton.tintColor = .white
        pauseButton.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        pauseButton.layer.cornerRadius = 20
        pauseButton.contentEdgeInsets = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        addSubview(pauseButton)
        pauseButton.addTarget(self, action: #selector(pauseButtonTapped), for: .touchUpInside)
        
        // 配置计分板
        scoreBoard.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scoreBoard)
        
        // 设置约束
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            backButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            pauseButton.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            pauseButton.leadingAnchor.constraint(equalTo: backButton.trailingAnchor, constant: 10),
            pauseButton.widthAnchor.constraint(equalToConstant: 40),
            pauseButton.heightAnchor.constraint(equalToConstant: 40),
            
            scoreBoard.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            scoreBoard.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
            scoreBoard.widthAnchor.constraint(greaterThanOrEqualToConstant: 120),
            scoreBoard.heightAnchor.constraint(greaterThanOrEqualToConstant: 40),
            scoreBoard.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10)
        ])
    }
    
    // MARK: - 按钮操作
    
    @objc private func backButtonTapped() {
        ServiceLocator.shared.audioService?.playSoundEffect(.buttonTap)
        ServiceLocator.shared.hapticService?.trigger(.selection)
        onBackButtonTapped?()
    }
    
    @objc private func pauseButtonTapped() {
        isPaused.toggle()
        updatePauseButton()
        
        ServiceLocator.shared.audioService?.playSoundEffect(.buttonTap)
        ServiceLocator.shared.hapticService?.trigger(.selection)
        onPauseButtonTapped?()
    }
    
    /// 更新暂停按钮
    private func updatePauseButton() {
        let imageName = isPaused ? "play.fill" : "pause.fill"
        pauseButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    // MARK: - 公开方法
    
    /// 更新分数
    func updateScore(_ score: Int) {
        scoreBoard.updateScore(score, animated: true)
    }
    
    /// 更新连击
    func updateCombo(_ combo: Int, multiplier: Double) {
        scoreBoard.updateCombo(combo, multiplier: multiplier)
    }
    
    /// 重置
    func reset() {
        scoreBoard.reset()
        isPaused = false
        updatePauseButton()
    }
    
    /// 设置暂停状态
    func setPaused(_ paused: Bool) {
        isPaused = paused
        updatePauseButton()
    }
    
    /// 应用主题
    func applyTheme(_ theme: GameTheme) {
        scoreBoard.applyTheme(theme)
    }
}
