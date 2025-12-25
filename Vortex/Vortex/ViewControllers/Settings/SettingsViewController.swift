//
//  SettingsViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 设置视图控制器
class SettingsViewController: UIViewController {
    /// 滚动视图
    private let scrollView = UIScrollView()
    
    /// 内容容器
    private let contentStack = UIStackView()
    
    /// 返回按钮
    private let backButton = NavigationalRetreatButton()
    
    /// 配置管理器
    private let configManager = GameConfigurationManager.shared
    
    /// 当前配置
    private var configuration: GameConfiguration
    
    // MARK: - 初始化
    
    init() {
        self.configuration = configManager.currentConfiguration
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 生命周期
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadSettings()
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
        titleLabel.text = "Settings"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        // 滚动视图
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        // 内容容器
        contentStack.axis = .vertical
        contentStack.spacing = 15
        contentStack.alignment = .fill
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 15),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
        
        createSettingsSections()
    }
    
    /// 创建设置区域
    private func createSettingsSections() {
        // 音频设置
        let audioSection = createSection(title: "Audio Settings")
        contentStack.addArrangedSubview(audioSection)
        
        let soundEffectsSwitch = createSwitchRow(
            title: "Sound Effects",
            isOn: configuration.audioSettings.soundEffectsEnabled,
            action: #selector(soundEffectsSwitchChanged(_:))
        )
        audioSection.addArrangedSubview(soundEffectsSwitch)
        
        let musicSwitch = createSwitchRow(
            title: "Background Music",
            isOn: configuration.audioSettings.musicEnabled,
            action: #selector(musicSwitchChanged(_:))
        )
        audioSection.addArrangedSubview(musicSwitch)
        
        let hapticSwitch = createSwitchRow(
            title: "Haptic Feedback",
            isOn: configuration.audioSettings.hapticFeedbackEnabled,
            action: #selector(hapticSwitchChanged(_:))
        )
        audioSection.addArrangedSubview(hapticSwitch)
        
        // 显示设置
        let displaySection = createSection(title: "Display Settings")
        contentStack.addArrangedSubview(displaySection)
        
        let comboSwitch = createSwitchRow(
            title: "Show Combo",
            isOn: configuration.displaySettings.showCombo,
            action: #selector(comboSwitchChanged(_:))
        )
        displaySection.addArrangedSubview(comboSwitch)
        
        let particlesSwitch = createSwitchRow(
            title: "Particle Effects",
            isOn: configuration.displaySettings.enableParticleEffects,
            action: #selector(particlesSwitchChanged(_:))
        )
        displaySection.addArrangedSubview(particlesSwitch)
        
        let shakeSwitch = createSwitchRow(
            title: "Screen Shake",
            isOn: configuration.displaySettings.enableScreenShake,
            action: #selector(shakeSwitchChanged(_:))
        )
        displaySection.addArrangedSubview(shakeSwitch)
        
        // 游戏设置
        let gameSection = createSection(title: "Game Settings")
        contentStack.addArrangedSubview(gameSection)
        
        let comboSystemSwitch = createSwitchRow(
            title: "Combo System",
            isOn: configuration.parameters.enableComboSystem,
            action: #selector(comboSystemSwitchChanged(_:))
        )
        gameSection.addArrangedSubview(comboSystemSwitch)
        
        // 按钮区域
        let buttonSection = createSection(title: "Actions")
        contentStack.addArrangedSubview(buttonSection)
        
        let resetButton = createActionButton(title: "Reset to Default", action: #selector(resetToDefault))
        buttonSection.addArrangedSubview(resetButton)
    }
    
    /// 创建区域
    private func createSection(title: String) -> UIStackView {
        let section = UIStackView()
        section.axis = .vertical
        section.spacing = 10
        section.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        section.layer.cornerRadius = 15
        section.isLayoutMarginsRelativeArrangement = true
        section.layoutMargins = UIEdgeInsets(top: 15, left: 15, bottom: 15, right: 15)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = .white
        section.addArrangedSubview(titleLabel)
        
        return section
    }
    
    /// 创建开关行
    private func createSwitchRow(title: String, isOn: Bool, action: Selector) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.heightAnchor.constraint(equalToConstant: 40).isActive = true
        
        let label = UILabel()
        label.text = title
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(label)
        
        let switchControl = UISwitch()
        switchControl.isOn = isOn
        switchControl.addTarget(self, action: action, for: .valueChanged)
        switchControl.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(switchControl)
        
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            
            switchControl.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            switchControl.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        
        return container
    }
    
    /// 创建操作按钮
    private func createActionButton(title: String, action: Selector) -> UIButton {
        let button = StylizedInteractionButton(
            title: title,
            colors: [
                UIColor.systemRed.withAlphaComponent(0.8),
                UIColor.systemOrange.withAlphaComponent(0.8)
            ]
        )
        button.translatesAutoresizingMaskIntoConstraints = false
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }
    
    /// 加载设置
    private func loadSettings() {
        configuration = configManager.currentConfiguration
    }
    
    /// 保存设置
    private func saveSettings() {
        configManager.updateConfiguration(configuration)
        print("💾 [Settings] 设置已保存")
    }
    
    // MARK: - 操作
    
    @objc private func soundEffectsSwitchChanged(_ sender: UISwitch) {
        configuration.audioSettings.soundEffectsEnabled = sender.isOn
        AudioManager.shared.setSoundEffectsEnabled(sender.isOn)
        saveSettings()
    }
    
    @objc private func musicSwitchChanged(_ sender: UISwitch) {
        configuration.audioSettings.musicEnabled = sender.isOn
        AudioManager.shared.setMusicEnabled(sender.isOn)
        saveSettings()
    }
    
    @objc private func hapticSwitchChanged(_ sender: UISwitch) {
        configuration.audioSettings.hapticFeedbackEnabled = sender.isOn
        HapticManager.shared.setEnabled(sender.isOn)
        saveSettings()
    }
    
    @objc private func comboSwitchChanged(_ sender: UISwitch) {
        configuration.displaySettings.showCombo = sender.isOn
        saveSettings()
    }
    
    @objc private func particlesSwitchChanged(_ sender: UISwitch) {
        configuration.displaySettings.enableParticleEffects = sender.isOn
        saveSettings()
    }
    
    @objc private func shakeSwitchChanged(_ sender: UISwitch) {
        configuration.displaySettings.enableScreenShake = sender.isOn
        saveSettings()
    }
    
    @objc private func comboSystemSwitchChanged(_ sender: UISwitch) {
        configuration.parameters.enableComboSystem = sender.isOn
        saveSettings()
    }
    
    @objc private func resetToDefault() {
        let alert = UIAlertController(
            title: "Reset Settings",
            message: "Are you sure you want to reset all settings to default?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { [weak self] _ in
            self?.performReset()
        })
        
        present(alert, animated: true)
    }
    
    private func performReset() {
        configManager.resetToDefault()
        
        // 重新加载UI
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        createSettingsSections()
        
        ServiceLocator.shared.hapticService?.trigger(.success)
        print("🔄 [Settings] 设置已重置")
    }
    
    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
}
