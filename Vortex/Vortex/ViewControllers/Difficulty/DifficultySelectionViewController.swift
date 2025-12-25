//
//  DifficultySelectionViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 难度选择视图控制器
class DifficultySelectionViewController: UIViewController {
    /// 内容容器
    private let contentStack = UIStackView()
    
    /// 返回按钮
    private let backButton = NavigationalRetreatButton()
    
    /// 游戏模式
    private let gameMode: GameplayArchetype
    
    /// 配置管理器
    private let configManager = GameConfigurationManager.shared
    
    // MARK: - 初始化
    
    /// 初始化
    /// - Parameter gameMode: 游戏模式
    init(gameMode: GameplayArchetype) {
        self.gameMode = gameMode
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 生命周期
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    /// 设置UI
    private func setupUI() {
        view.incorporateBackgroundImagery(imageName: "vortexiofImage", overlayTransparency: 0.3)
        
        // 返回按钮
        backButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backButton)
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        
        // 标题
        let titleLabel = UILabel()
        titleLabel.text = "Select Difficulty"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        // 副标题
        let subtitleLabel = UILabel()
        subtitleLabel.text = gameMode.nomenclature
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.textColor = .white
        subtitleLabel.textAlignment = .center
        subtitleLabel.alpha = 0.8
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(subtitleLabel)
        
        // 内容容器
        contentStack.axis = .vertical
        contentStack.spacing = 15
        contentStack.alignment = .fill
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(contentStack)
        
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 15),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 15),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5),
            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            contentStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            contentStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            contentStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30)
        ])
        
        createDifficultyButtons()
    }
    
    /// 创建难度按钮
    private func createDifficultyButtons() {
        let difficulties: [GameDifficulty] = [.easy, .medium, .hard, .expert]
        
        for difficulty in difficulties {
            let button = createDifficultyButton(for: difficulty)
            contentStack.addArrangedSubview(button)
        }
    }
    
    /// 创建难度按钮
    private func createDifficultyButton(for difficulty: GameDifficulty) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.heightAnchor.constraint(equalToConstant: 100).isActive = true
        
        // 背景
        let background = UIView()
        background.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        background.layer.cornerRadius = 15
        background.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(background)
        
        // 标题
        let titleLabel = UILabel()
        titleLabel.text = difficulty.displayName
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        background.addSubview(titleLabel)
        
        // 描述
        let descLabel = UILabel()
        descLabel.text = difficulty.description
        descLabel.font = UIFont.systemFont(ofSize: 14)
        descLabel.textColor = .white
        descLabel.alpha = 0.8
        descLabel.numberOfLines = 0
        descLabel.translatesAutoresizingMaskIntoConstraints = false
        background.addSubview(descLabel)
        
        // 图标
        let iconLabel = UILabel()
        iconLabel.font = UIFont.systemFont(ofSize: 32)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        background.addSubview(iconLabel)
        
        switch difficulty {
        case .easy:
            iconLabel.text = "🌱"
        case .medium:
            iconLabel.text = "🔥"
        case .hard:
            iconLabel.text = "⚡"
        case .expert:
            iconLabel.text = "💀"
        case .custom:
            iconLabel.text = "⚙️"
        }
        
        NSLayoutConstraint.activate([
            background.topAnchor.constraint(equalTo: container.topAnchor),
            background.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            background.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            
            iconLabel.leadingAnchor.constraint(equalTo: background.leadingAnchor, constant: 20),
            iconLabel.centerYAnchor.constraint(equalTo: background.centerYAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: background.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 15),
            titleLabel.trailingAnchor.constraint(equalTo: background.trailingAnchor, constant: -15),
            
            descLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5),
            descLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor)
        ])
        
        // 添加点击手势
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(difficultyTapped(_:)))
        container.addGestureRecognizer(tapGesture)
        container.tag = difficulty.hashValue
        
        return container
    }
    
    @objc private func difficultyTapped(_ gesture: UITapGestureRecognizer) {
        guard let container = gesture.view else { return }
        
        // 找到对应的难度
        let difficulties: [GameDifficulty] = [.easy, .medium, .hard, .expert]
        guard let difficulty = difficulties.first(where: { $0.hashValue == container.tag }) else { return }
        
        // 更新配置
        configManager.updateDifficulty(difficulty)
        
        // 播放音效和触觉反馈
        ServiceLocator.shared.audioService?.playSoundEffect(.buttonTap)
        ServiceLocator.shared.hapticService?.trigger(.selection)
        
        // 动画效果
        UIView.animate(withDuration: 0.1) {
            container.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        } completion: { _ in
            UIView.animate(withDuration: 0.1) {
                container.transform = .identity
            } completion: { _ in
                self.startGame(with: difficulty)
            }
        }
    }
    
    /// 开始游戏
    private func startGame(with difficulty: GameDifficulty) {
        // 创建游戏配置
        var config = configManager.currentConfiguration
        config.gameMode = gameMode
        config.difficulty = difficulty
        config.parameters = GameParameters.makeForDifficulty(difficulty)
        configManager.updateConfiguration(config)
        
        // 跳转到游戏界面
        let gameVC = RefactoredGameplayViewController(configuration: config)
        navigationController?.pushViewController(gameVC, animated: true)
        
        print("🎮 [DifficultySelection] 开始游戏 - 模式: \(gameMode.nomenclature), 难度: \(difficulty.displayName)")
    }
    
    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
}
