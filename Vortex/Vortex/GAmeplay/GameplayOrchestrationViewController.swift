//
//  GameplayOrchestrationViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/1.
//

import UIKit

class GameplayOrchestrationViewController: UIViewController {
    
    private let gameplayArchetype: GameplayArchetype
    private var currentTally: Int = 0
    private var activeTileViews: [MahjongTileView] = []
    private var tileGenerationTimer: Timer?
    private var tileMovementTimer: Timer?
    private var isGameplayActive = true
    
    // UI Components
    private let tallyLabel = UILabel()
    private let numericalButtonsContainer = UIView()
    private let tileDescendingZone = UIView()
    private let demarcationLine = UIView()
    private var numericalButtons: [Int: UIButton] = [:]
    private let retreatButton = NavigationalRetreatButton()
    
    // Constants
    private let tileWidthDimension: CGFloat = 50
    private let tileFallingVelocity: CGFloat = 1.5
    private let tileSpawnInterval: TimeInterval = 1.2
    private let buttonZoneHeight: CGFloat = 120
    
    init(mode: GameplayArchetype) {
        self.gameplayArchetype = mode
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUserInterface()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 在视图布局完成后启动游戏
        if tileGenerationTimer == nil {
            initiateGameplay()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        terminateAllTimers()
    }
    
    deinit {
        terminateAllTimers()
    }
}

// MARK: - UI Configuration
extension GameplayOrchestrationViewController {
    private func configureUserInterface() {
        view.incorporateBackgroundImagery(imageName: "vortexiofImage", overlayTransparency: 0.3)
        
        fabricateRetreatButton()
        fabricateTallyDisplay()
        fabricateDemarcationLine()
        fabricateNumericalButtons()
        fabricateTileZone()
    }
    
    private func fabricateRetreatButton() {
        retreatButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(retreatButton)
        
        NSLayoutConstraint.activate([
            retreatButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            retreatButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 15),
            retreatButton.widthAnchor.constraint(equalToConstant: 40),
            retreatButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        retreatButton.addTarget(self, action: #selector(executeRetreat), for: .touchUpInside)
    }
    
    private func fabricateTallyDisplay() {
        tallyLabel.text = "Score: 0"
        tallyLabel.font = UIFont.boldSystemFont(ofSize: 24)
        tallyLabel.textColor = .white
        tallyLabel.textAlignment = .center
        tallyLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let backgroundView = UIView()
        backgroundView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        backgroundView.implementRoundedCorners(radius: 15)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundView)
        backgroundView.addSubview(tallyLabel)
        
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -15),
            backgroundView.widthAnchor.constraint(greaterThanOrEqualToConstant: 120),
            backgroundView.heightAnchor.constraint(equalToConstant: 40),
            
            tallyLabel.centerXAnchor.constraint(equalTo: backgroundView.centerXAnchor),
            tallyLabel.centerYAnchor.constraint(equalTo: backgroundView.centerYAnchor),
            tallyLabel.leadingAnchor.constraint(equalTo: backgroundView.leadingAnchor, constant: 15),
            tallyLabel.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor, constant: -15)
        ])
    }
    
    private func fabricateDemarcationLine() {
        demarcationLine.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.8)
        demarcationLine.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(demarcationLine)
        
        NSLayoutConstraint.activate([
            demarcationLine.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -buttonZoneHeight),
            demarcationLine.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            demarcationLine.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            demarcationLine.heightAnchor.constraint(equalToConstant: 3)
        ])
    }
    
    private func fabricateNumericalButtons() {
        numericalButtonsContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(numericalButtonsContainer)
        
        NSLayoutConstraint.activate([
            numericalButtonsContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            numericalButtonsContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            numericalButtonsContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            numericalButtonsContainer.heightAnchor.constraint(equalToConstant: buttonZoneHeight - 20)
        ])
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.distribution = .fillEqually
        stackView.alignment = .fill
        stackView.translatesAutoresizingMaskIntoConstraints = false
        numericalButtonsContainer.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: numericalButtonsContainer.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: numericalButtonsContainer.bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: numericalButtonsContainer.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: numericalButtonsContainer.trailingAnchor)
        ])
        
        for index in 1...9 {
            let button = UIButton(type: .system)
            button.setTitle("\(index)", for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 22)
            button.backgroundColor = UIColor.procureColorByIndex(index - 1).withAlphaComponent(0.7)
            button.implementRoundedCorners(radius: 12)
            button.tag = index
            button.addTarget(self, action: #selector(numericalButtonActivated(_:)), for: .touchUpInside)
            
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOffset = CGSize(width: 0, height: 2)
            button.layer.shadowRadius = 4
            button.layer.shadowOpacity = 0.3
            button.layer.masksToBounds = false
            
            stackView.addArrangedSubview(button)
            numericalButtons[index] = button
        }
    }
    
    private func fabricateTileZone() {
        tileDescendingZone.translatesAutoresizingMaskIntoConstraints = false
        tileDescendingZone.clipsToBounds = true
        view.insertSubview(tileDescendingZone, at: 2)
        
        NSLayoutConstraint.activate([
            tileDescendingZone.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
            tileDescendingZone.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tileDescendingZone.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tileDescendingZone.bottomAnchor.constraint(equalTo: demarcationLine.topAnchor)
        ])
    }
}

// MARK: - Game Logic
extension GameplayOrchestrationViewController {
    private func initiateGameplay() {
        
        tileGenerationTimer = Timer.scheduledTimer(withTimeInterval: tileSpawnInterval, repeats: true) { [weak self] _ in
            self?.generateMahjongTile()
        }
        
        tileMovementTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [weak self] _ in
            self?.updateTilePositions()
        }
    }
    
    private func generateMahjongTile() {
        guard isGameplayActive,
              let tileset = MahjongTileRepository.sharedInstance.procureArbitraryTileset() else {
            return
        }
        
        let tileView = MahjongTileView(tileset: tileset, mode: gameplayArchetype)
        // 设置bounds而不是frame，这样旋转时不会出问题
        tileView.bounds = CGRect(x: 0, y: 0, width: tileWidthDimension, height: tileWidthDimension * 1.46)
        
    
        // 计算初始center位置（在屏幕上方）
        let xPosition = CGFloat.random(in: tileWidthDimension/2 + 20...(tileDescendingZone.bounds.width - tileWidthDimension/2 - 20))
        let initialY = -tileWidthDimension * 1.46 / 2
        tileView.center = CGPoint(x: xPosition, y: initialY)
        
        tileDescendingZone.addSubview(tileView)
        
        // 先应用旋转动画再添加到数组
        tileView.initiateAnimation()
        activeTileViews.append(tileView)

    }
    
    private func updateTilePositions() {
        guard isGameplayActive else { return }
        
        let demarcationY = tileDescendingZone.bounds.height
        
        for tileView in activeTileViews {
            // 使用center来移动，避免旋转后frame变化导致的问题
            tileView.center.y += tileFallingVelocity
            
            // 检查麻将的中心点是否超过分界线
            if tileView.center.y >= demarcationY {
                terminateGameplay()
                return
            }
        }
    }
    
    @objc private func numericalButtonActivated(_ sender: UIButton) {
        guard isGameplayActive else { return }
        
        let targetValue = sender.tag
        let matchingTiles = activeTileViews.filter { $0.tileset.numericalValue == targetValue }
        
        if matchingTiles.isEmpty {
            sender.executeVibrateAnimation()
            return
        }
        
        for (index, tileView) in matchingTiles.enumerated() {
            tileView.executeScaleDisappearance()
            activeTileViews.removeAll { $0 === tileView }
            currentTally += 10
        }
        
        sender.executePulseAnimation()
        refreshTallyDisplay()
    }
    
    private func refreshTallyDisplay() {
        tallyLabel.text = "Score: \(currentTally)"
        tallyLabel.executePulseAnimation()
    }
    
    private func terminateGameplay() {
        guard isGameplayActive else { return }
        isGameplayActive = false
        terminateAllTimers()
        
        let record = GameArchiveEntry(
            uniqueIdentifier: UUID().uuidString,
            finalTally: currentTally,
            gameplayArchetype: gameplayArchetype.rawValue,
            chronologicalTimestamp: Date()
        )
        ArchiveRepository.sharedInstance.preserveGameRecord(record)
        
        presentTerminationAlert()
    }
    
    private func terminateAllTimers() {
        tileGenerationTimer?.invalidate()
        tileGenerationTimer = nil
        tileMovementTimer?.invalidate()
        tileMovementTimer = nil
    }
    
    private func presentTerminationAlert() {
        let alert = UIAlertController(
            title: "Game Concluded",
            message: "Your final score: \(currentTally)\nMode: \(gameplayArchetype.nomenclature)",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.resetGameplay()
        })
        
        alert.addAction(UIAlertAction(title: "Return to Menu", style: .cancel) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        
        present(alert, animated: true)
    }
    
    private func resetGameplay() {
        currentTally = 0
        isGameplayActive = true
        
        for tileView in activeTileViews {
            tileView.removeFromSuperview()
        }
        activeTileViews.removeAll()
        
        refreshTallyDisplay()
        initiateGameplay()
    }
    
    @objc private func executeRetreat() {
        terminateAllTimers()
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - Mahjong Tile View
class MahjongTileView: UIImageView {
    let tileset: MahjongTileset
    private let mode: GameplayArchetype
    private var rotationAnimation: CABasicAnimation?
    
    init(tileset: MahjongTileset, mode: GameplayArchetype) {
        self.tileset = tileset
        self.mode = mode
        super.init(frame: .zero)
        
        configureAppearance()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func configureAppearance() {
        image = tileset.tileImage
        contentMode = .scaleAspectFit
        clipsToBounds = true
        backgroundColor = UIColor.white.withAlphaComponent(0.15)
        
        // 使用layer属性而不是implementRoundedCorners，这样在旋转时更稳定
        layer.cornerRadius = 6
        layer.borderWidth = 2
        layer.borderColor = UIColor.white.cgColor
        layer.masksToBounds = true
        
        // 添加阴影效果（阴影在masksToBounds之外，所以需要单独处理）
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 3
        layer.shadowOpacity = 0.3
        
     
    }
    
    func initiateAnimation() {
      
        
        switch mode {
        case .classical:
            break
            
        case .rotationalAngle:
            let randomAngle = CGFloat.random(in: -45...45) * .pi / 180
            let degrees = randomAngle * 180 / .pi
            
            // 使用transform进行旋转，但确保不影响bounds
            transform = CGAffineTransform(rotationAngle: randomAngle)
            
            
        case .perpetualSpin:
            let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
            rotation.fromValue = 0
            rotation.toValue = Bool.random() ? 2 * CGFloat.pi : -2 * CGFloat.pi
            rotation.duration = Double.random(in: 2...4)
            rotation.repeatCount = .infinity
            rotation.timingFunction = CAMediaTimingFunction(name: .linear)
            layer.add(rotation, forKey: "perpetualRotation")
            rotationAnimation = rotation
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // 确保圆角和边框在布局变化后仍然正确
        layer.cornerRadius = 6
    }
}

