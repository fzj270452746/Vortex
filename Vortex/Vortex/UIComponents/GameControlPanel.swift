//
//  GameControlPanel.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 游戏控制面板 - 包含数字按钮的控制面板
class GameControlPanel: UIView {
    /// 按钮容器
    private let buttonsContainer = UIStackView()
    
    /// 数字按钮字典
    private var numberButtons: [Int: GameNumberButton] = [:]
    
    /// 按钮点击回调
    var onButtonTapped: ((Int) -> Void)?
    
    /// 动画协调器
    private let animationCoordinator = AnimationCoordinatorImpl.shared
    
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
        // 配置按钮容器
        buttonsContainer.axis = .horizontal
        buttonsContainer.spacing = 8
        buttonsContainer.distribution = .fillEqually
        buttonsContainer.alignment = .fill
        buttonsContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(buttonsContainer)
        
        NSLayoutConstraint.activate([
            buttonsContainer.topAnchor.constraint(equalTo: topAnchor),
            buttonsContainer.leadingAnchor.constraint(equalTo: leadingAnchor),
            buttonsContainer.trailingAnchor.constraint(equalTo: trailingAnchor),
            buttonsContainer.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        // 创建9个数字按钮
        for number in 1...9 {
            let button = GameNumberButton(number: number)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.addTarget(self, action: #selector(numberButtonTapped(_:)), for: .touchUpInside)
            
            buttonsContainer.addArrangedSubview(button)
            numberButtons[number] = button
        }
    }
    
    // MARK: - 按钮操作
    
    /// 数字按钮点击
    @objc private func numberButtonTapped(_ sender: GameNumberButton) {
        guard let number = sender.number else { return }
        
        // 播放音效
        ServiceLocator.shared.audioService?.playSoundEffect(.buttonTap)
        
        // 触觉反馈
        ServiceLocator.shared.hapticService?.trigger(.selection)
        
        // 动画效果
        animationCoordinator.animateButtonPulse(sender)
        
        // 触发回调
        onButtonTapped?(number)
        
        print("🔢 [GameControlPanel] 按钮点击: \(number)")
    }
    
    /// 震动指定按钮
    /// - Parameter number: 按钮数字
    func shakeButton(number: Int) {
        guard let button = numberButtons[number] else { return }
        animationCoordinator.animateButtonShake(button)
    }
    
    /// 高亮指定按钮
    /// - Parameters:
    ///   - number: 按钮数字
    ///   - duration: 持续时间
    func highlightButton(number: Int, duration: TimeInterval = 0.5) {
        guard let button = numberButtons[number] else { return }
        button.highlight(duration: duration)
    }
    
    /// 启用所有按钮
    func enableAllButtons() {
        for button in numberButtons.values {
            button.isEnabled = true
        }
    }
    
    /// 禁用所有按钮
    func disableAllButtons() {
        for button in numberButtons.values {
            button.isEnabled = false
        }
    }
    
    /// 应用主题
    /// - Parameter theme: 游戏主题
    func applyTheme(_ theme: GameTheme) {
        for button in numberButtons.values {
            button.applyTheme(theme)
        }
    }
}

// MARK: - 游戏数字按钮
/// 游戏数字按钮
class GameNumberButton: UIButton {
    /// 按钮数字
    var number: Int?
    
    /// 渐变层
    private let gradientLayer = CAGradientLayer()
    
    /// 原始背景色
    private var originalColors: [CGColor] = []
    
    // MARK: - 初始化
    
    /// 初始化
    /// - Parameter number: 按钮数字
    init(number: Int) {
        self.number = number
        super.init(frame: .zero)
        setupButton()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButton()
    }
    
    /// 设置按钮
    private func setupButton() {
        guard let number = number else { return }
        
        // 设置标题
        setTitle("\(number)", for: .normal)
        setTitleColor(.white, for: .normal)
        titleLabel?.font = UIFont.boldSystemFont(ofSize: 22)
        
        // 设置渐变背景
        let color = UIColor.procureColorByIndex(number - 1)
        originalColors = [
            color.withAlphaComponent(0.8).cgColor,
            color.withAlphaComponent(0.6).cgColor
        ]
        
        gradientLayer.colors = originalColors
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        layer.insertSublayer(gradientLayer, at: 0)
        
        // 设置圆角
        layer.cornerRadius = 12
        layer.masksToBounds = true
        
        // 设置阴影
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.3
        layer.masksToBounds = false
        
        // 添加边框
        layer.borderWidth = 2
        layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        layer.cornerRadius = 12
    }
    
    // MARK: - 交互效果
    
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.transform = self.isHighlighted ? 
                    CGAffineTransform(scaleX: 0.95, y: 0.95) : .identity
                self.alpha = self.isHighlighted ? 0.7 : 1.0
            }
        }
    }
    
    override var isEnabled: Bool {
        didSet {
            alpha = isEnabled ? 1.0 : 0.5
        }
    }
    
    // MARK: - 公开方法
    
    /// 高亮按钮
    /// - Parameter duration: 持续时间
    func highlight(duration: TimeInterval) {
        let originalTransform = transform
        
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
            self.layer.borderColor = UIColor.white.cgColor
            self.layer.borderWidth = 3
        } completion: { _ in
            UIView.animate(withDuration: 0.1, delay: duration, options: []) {
                self.transform = originalTransform
                self.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
                self.layer.borderWidth = 2
            }
        }
    }
    
    /// 应用主题
    /// - Parameter theme: 游戏主题
    func applyTheme(_ theme: GameTheme) {
        // 可以根据主题调整按钮颜色
        layer.borderColor = theme.textColor.toUIColor.withAlphaComponent(0.3).cgColor
    }
}
