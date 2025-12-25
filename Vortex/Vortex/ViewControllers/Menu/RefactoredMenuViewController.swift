//
//  RefactoredMenuViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 重构后的主菜单视图控制器
class RefactoredMenuViewController: UIViewController {
    /// 主容器
    private let mainStack = UIStackView()
    
    /// 游戏模式容器
    private let modesStack = UIStackView()
    
    /// 功能按钮容器
    private let featuresStack = UIStackView()
    
    /// 配置管理器
    private let configManager = GameConfigurationManager.shared
    
    /// 主题管理器
    private let themeManager = ThemeManager.shared
    
    // MARK: - 生命周期
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        // 初始化数据库
        _ = DatabaseManager.shared
        
        print("🎮 [RefactoredMenu] 主菜单加载完成")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        
        // 应用当前主题
        applyCurrentTheme()
    }
    
    // MARK: - UI设置
    
    /// 设置UI
    private func setupUI() {
        // 应用主题
        applyCurrentTheme()
        
        // 主容器
        mainStack.axis = .vertical
        mainStack.spacing = 30
        mainStack.alignment = .fill
        mainStack.distribution = .equalSpacing
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
        
        // 创建游戏模式区域
        modesStack.axis = .vertical
        modesStack.spacing = 20
        modesStack.alignment = .fill
        modesStack.distribution = .fillEqually
        mainStack.addArrangedSubview(modesStack)
        
        createModeButtons()
        
        // 创建功能按钮区域
        featuresStack.axis = .vertical
        featuresStack.spacing = 15
        featuresStack.alignment = .fill
        featuresStack.distribution = .fillEqually
        mainStack.addArrangedSubview(featuresStack)
        
        createFeatureButtons()
    }
    
    /// 创建游戏模式按钮
    private func createModeButtons() {
        // 标准模式
        let classicalButton = createModeButton(
            title: "Standard Mode",
            colors: [
                UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0),
                UIColor(red: 0.4, green: 0.3, blue: 0.9, alpha: 1.0)
            ],
            mode: .classical
        )
        modesStack.addArrangedSubview(classicalButton)
        
        // 旋转模式
        let rotationButton = createModeButton(
            title: "Rotational Angle Mode",
            colors: [
                UIColor(red: 1.0, green: 0.4, blue: 0.4, alpha: 1.0),
                UIColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0)
            ],
            mode: .rotationalAngle
        )
        modesStack.addArrangedSubview(rotationButton)
        
        // 持续旋转模式
        let spinButton = createModeButton(
            title: "Perpetual Spin Mode",
            colors: [
                UIColor(red: 0.4, green: 0.8, blue: 0.5, alpha: 1.0),
                UIColor(red: 0.2, green: 0.7, blue: 0.8, alpha: 1.0)
            ],
            mode: .perpetualSpin
        )
        modesStack.addArrangedSubview(spinButton)
    }
    
    /// 创建模式按钮
    private func createModeButton(title: String, colors: [UIColor], mode: GameplayArchetype) -> UIButton {
        let button = StylizedInteractionButton(title: title, colors: colors)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.heightAnchor.constraint(equalToConstant: 60).isActive = true
        button.tag = mode.rawValue
        button.addTarget(self, action: #selector(modeButtonTapped(_:)), for: .touchUpInside)
        return button
    }
    
    /// 创建功能按钮
    private func createFeatureButtons() {
        let buttonsConfig: [(String, [UIColor], Selector)] = [
            ("Instructions", [UIColor(red: 0.7, green: 0.5, blue: 0.9, alpha: 1.0), UIColor(red: 0.9, green: 0.4, blue: 0.7, alpha: 1.0)], #selector(showInstructions)),
            ("Records", [UIColor(red: 1.0, green: 0.7, blue: 0.3, alpha: 1.0), UIColor(red: 1.0, green: 0.5, blue: 0.5, alpha: 1.0)], #selector(showRecords)),
            ("Achievements", [UIColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0), UIColor(red: 1.0, green: 0.6, blue: 0.0, alpha: 1.0)], #selector(showAchievements)),
            ("Statistics", [UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0), UIColor(red: 0.5, green: 0.4, blue: 0.9, alpha: 1.0)], #selector(showStatistics)),
            ("Themes", [UIColor(red: 0.8, green: 0.3, blue: 0.9, alpha: 1.0), UIColor(red: 0.6, green: 0.5, blue: 1.0, alpha: 1.0)], #selector(showThemes)),
            ("Settings", [UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0), UIColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1.0)], #selector(showSettings))
        ]
        
        // 创建两行布局
        let row1 = createButtonRow(configs: Array(buttonsConfig.prefix(3)))
        let row2 = createButtonRow(configs: Array(buttonsConfig.suffix(3)))
        
        featuresStack.addArrangedSubview(row1)
        featuresStack.addArrangedSubview(row2)
    }
    
    /// 创建按钮行
    private func createButtonRow(configs: [(String, [UIColor], Selector)]) -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 15
        row.distribution = .fillEqually
        
        for (title, colors, action) in configs {
            let button = StylizedInteractionButton(title: title, colors: colors)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.heightAnchor.constraint(equalToConstant: 50).isActive = true
            button.addTarget(self, action: action, for: .touchUpInside)
            row.addArrangedSubview(button)
        }
        
        return row
    }
    
    /// 应用当前主题
    private func applyCurrentTheme() {
        let theme = themeManager.currentTheme
        view.incorporateBackgroundImagery(
            imageName: theme.backgroundImageName,
            overlayTransparency: theme.backgroundOverlayAlpha
        )
    }
    
    // MARK: - 按钮操作
    
    @objc private func modeButtonTapped(_ sender: UIButton) {
        guard let mode = GameplayArchetype(rawValue: sender.tag) else { return }
        
        // 播放音效
        ServiceLocator.shared.audioService?.playSoundEffect(.buttonTap)
        ServiceLocator.shared.hapticService?.trigger(.selection)
        
        // 跳转到难度选择
        let difficultyVC = DifficultySelectionViewController(gameMode: mode)
        navigationController?.pushViewController(difficultyVC, animated: true)
        
        print("🎮 [RefactoredMenu] 选择模式: \(mode.nomenclature)")
    }
    
    @objc private func showInstructions() {
        let instructionsVC = InstructionalViewController()
        navigationController?.pushViewController(instructionsVC, animated: true)
    }
    
    @objc private func showRecords() {
        let recordsVC = ArchivalRecordsViewController()
        navigationController?.pushViewController(recordsVC, animated: true)
    }
    
    @objc private func showAchievements() {
        let achievementsVC = AchievementsViewController()
        navigationController?.pushViewController(achievementsVC, animated: true)
    }
    
    @objc private func showStatistics() {
        let statsVC = StatisticsViewController()
        navigationController?.pushViewController(statsVC, animated: true)
    }
    
    @objc private func showThemes() {
        let themesVC = ThemeSelectionViewController()
        navigationController?.pushViewController(themesVC, animated: true)
    }
    
    @objc private func showSettings() {
        let settingsVC = SettingsViewController()
        navigationController?.pushViewController(settingsVC, animated: true)
    }
}
