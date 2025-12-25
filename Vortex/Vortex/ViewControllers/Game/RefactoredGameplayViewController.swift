//
//  RefactoredGameplayViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 重构后的游戏视图控制器 - 使用MVVM架构
class RefactoredGameplayViewController: UIViewController {
    /// 游戏视图模型
    private var viewModel: GameViewModel!
    
    /// UI组件
    private let headerView = GameHeaderView()
    private let tileContainer = TileContainerView()
    private let boundaryLine = BoundaryLineView()
    private let controlPanel = GameControlPanel()
    
    /// 游戏配置
    private let configuration: GameConfiguration
    
    /// 粒子效果生成器
    private let particleGenerator = ParticleEffectGeneratorImpl()
    
    // MARK: - 初始化
    
    /// 初始化
    /// - Parameter configuration: 游戏配置
    init(configuration: GameConfiguration) {
        self.configuration = configuration
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 生命周期
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupViewModel()
        print("🎮 [RefactoredGameplay] 视图加载完成")
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startGame()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if viewModel.isPlaying {
            viewModel.pauseGame()
        }
    }
    
    deinit {
        print("🗑️ [RefactoredGameplay] 视图控制器释放")
    }
    
    // MARK: - UI设置
    
    /// 设置UI
    private func setupUI() {
        // 应用主题
        let theme = ThemeManager.shared.currentTheme
        view.incorporateBackgroundImagery(
            imageName: theme.backgroundImageName,
            overlayTransparency: theme.backgroundOverlayAlpha
        )
        
        // 麻将容器
        tileContainer.translatesAutoresizingMaskIntoConstraints = false
        view.insertSubview(tileContainer, at: 2)
        
        // 分界线
        boundaryLine.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(boundaryLine)
        boundaryLine.applyTheme(theme)
        
        // 控制面板
        controlPanel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(controlPanel)
        controlPanel.onButtonTapped = { [weak self] number in
            self?.handleNumberButtonTapped(number)
        }
        
        // 头部视图
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)
        headerView.onBackButtonTapped = { [weak self] in
            self?.handleBackButton()
        }
        headerView.onPauseButtonTapped = { [weak self] in
            self?.handlePauseButton()
        }
        
        // 设置约束
        let buttonZoneHeight = configuration.parameters.buttonZoneHeight
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 60),
            
            boundaryLine.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            boundaryLine.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            boundaryLine.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -buttonZoneHeight),
            boundaryLine.heightAnchor.constraint(equalToConstant: 3),
            
            controlPanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            controlPanel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            controlPanel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            controlPanel.heightAnchor.constraint(equalToConstant: buttonZoneHeight - 20),
            
            tileContainer.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tileContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tileContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tileContainer.bottomAnchor.constraint(equalTo: boundaryLine.topAnchor)
        ])
    }
    
    /// 设置视图模型
    private func setupViewModel() {
        viewModel = GameViewModel(configuration: configuration)
        
        // 配置回调
        viewModel.onGameOver = { [weak self] score, duration in
            self?.handleGameOver(score: score, duration: duration)
        }
        
        viewModel.onScoreUpdate = { [weak self] score, delta in
            self?.handleScoreUpdate(score: score, delta: delta)
        }
        
        viewModel.onComboUpdate = { [weak self] combo, multiplier in
            self?.handleComboUpdate(combo: combo, multiplier: multiplier)
        }
    }
    
    // MARK: - 游戏控制
    
    /// 开始游戏
    private func startGame() {
        guard tileContainer.bounds.height > 0 else {
            print("⚠️ [RefactoredGameplay] 容器尺寸无效，延迟启动")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.startGame()
            }
            return
        }
        
        let boundaryY = tileContainer.bounds.height
        viewModel.startGame(containerView: tileContainer, boundaryY: boundaryY)
        
        print("▶️ [RefactoredGameplay] 游戏已启动")
    }
    
    /// 暂停/继续游戏
    private func handlePauseButton() {
        if viewModel.isPlaying {
            viewModel.pauseGame()
            controlPanel.disableAllButtons()
            showPauseMenu()
        } else {
            viewModel.resumeGame()
            controlPanel.enableAllButtons()
        }
    }
    
    /// 显示暂停菜单
    private func showPauseMenu() {
        let alert = UIAlertController(title: "Paused", message: nil, preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Resume", style: .default) { [weak self] _ in
            self?.viewModel.resumeGame()
            self?.controlPanel.enableAllButtons()
            self?.headerView.setPaused(false)
        })
        
        alert.addAction(UIAlertAction(title: "Restart", style: .default) { [weak self] _ in
            self?.restartGame()
        })
        
        alert.addAction(UIAlertAction(title: "Quit", style: .destructive) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        
        present(alert, animated: true)
    }
    
    /// 重新开始游戏
    private func restartGame() {
        tileContainer.clearAllTiles()
        headerView.reset()
        headerView.setPaused(false)
        controlPanel.enableAllButtons()
        
        let boundaryY = tileContainer.bounds.height
        viewModel.restartGame(containerView: tileContainer, boundaryY: boundaryY)
    }
    
    /// 返回按钮
    private func handleBackButton() {
        if viewModel.isPlaying {
            // 暂停游戏并显示确认对话框
            viewModel.pauseGame()
            controlPanel.disableAllButtons()
            
            let alert = UIAlertController(
                title: "Leave Game",
                message: "Are you sure you want to leave? Your progress will be lost.",
                preferredStyle: .alert
            )
            
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { [weak self] _ in
                self?.viewModel.resumeGame()
                self?.controlPanel.enableAllButtons()
            })
            
            alert.addAction(UIAlertAction(title: "Leave", style: .destructive) { [weak self] _ in
                self?.navigationController?.popViewController(animated: true)
            })
            
            present(alert, animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
    
    // MARK: - 游戏事件处理
    
    /// 处理数字按钮点击
    private func handleNumberButtonTapped(_ number: Int) {
        viewModel.eliminateTiles(withValue: number)
    }
    
    /// 处理分数更新
    private func handleScoreUpdate(score: Int, delta: Int) {
        headerView.updateScore(score)
        
        // 显示分数增加动画
        if configuration.displaySettings.enableParticleEffects {
            let position = CGPoint(
                x: view.bounds.width - 100,
                y: view.safeAreaInsets.top + 30
            )
            particleGenerator.generateParticleEffect(
                .scoreIncrease,
                at: position,
                in: view
            )
        }
    }
    
    /// 处理连击更新
    private func handleComboUpdate(combo: Int, multiplier: Double) {
        headerView.updateCombo(combo, multiplier: multiplier)
        
        // 连击特效
        if combo >= 5 && configuration.displaySettings.enableParticleEffects {
            let position = CGPoint(x: view.bounds.width / 2, y: view.bounds.height / 2)
            particleGenerator.generateParticleEffect(.combo, at: position, in: view)
        }
    }
    
    /// 处理游戏结束
    private func handleGameOver(score: Int, duration: TimeInterval) {
        print("🏁 [RefactoredGameplay] 游戏结束 - 分数: \(score)")
        
        // 禁用控制面板
        controlPanel.disableAllButtons()
        
        // 游戏结束特效
        if configuration.displaySettings.enableParticleEffects {
            let position = CGPoint(x: view.bounds.width / 2, y: view.bounds.height / 2)
            particleGenerator.generateParticleEffect(.gameOver, at: position, in: view)
        }
        
        // 延迟显示结果
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.showGameOverAlert(score: score, duration: duration)
        }
    }
    
    /// 显示游戏结束对话框
    private func showGameOverAlert(score: Int, duration: TimeInterval) {
        let alert = UIAlertController(
            title: "Game Over",
            message: String(format: "Score: %d\nTime: %.1fs\nMode: %@\nDifficulty: %@",
                          score,
                          duration,
                          configuration.gameMode.nomenclature,
                          configuration.difficulty.displayName),
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.restartGame()
        })
        
        alert.addAction(UIAlertAction(title: "Menu", style: .cancel) { [weak self] _ in
            self?.navigationController?.popToRootViewController(animated: true)
        })
        
        present(alert, animated: true)
    }
}
