//
//  StatisticsViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 统计视图控制器
class StatisticsViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let backButton = NavigationalRetreatButton()
    private let statisticsManager = StatisticsManager.shared
    private var statistics: GameStatistics!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadStatistics()
    }
    
    private func setupUI() {
        view.incorporateBackgroundImagery(imageName: "vortexiofImage", overlayTransparency: 0.3)
        
        backButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backButton)
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        
        let titleLabel = UILabel()
        titleLabel.text = "Statistics"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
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
    }
    
    private func loadStatistics() {
        statistics = statisticsManager.getStatistics()
        displayStatistics()
    }
    
    private func displayStatistics() {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let overviewCard = createStatCard(
            title: "Overview",
            items: [
                ("🎮", "Total Games", "\(statistics.totalGamesPlayed)"),
                ("⏱️", "Play Time", statisticsManager.getFormattedPlayTime()),
                ("🏆", "Achievements", "\(statistics.achievementsUnlocked)")
            ]
        )
        contentStack.addArrangedSubview(overviewCard)
        
        let scoreCard = createStatCard(
            title: "Scores",
            items: [
                ("🌟", "Highest Score", "\(statistics.highestScore)"),
                ("📊", "Average Score", String(format: "%.0f", statistics.averageScore)),
                ("💯", "Total Score", "\(statistics.totalScore)")
            ]
        )
        contentStack.addArrangedSubview(scoreCard)
        
        let performanceCard = createStatCard(
            title: "Performance",
            items: [
                ("⚡", "Highest Combo", "\(statistics.highestCombo)x"),
                ("🎯", "Accuracy", String(format: "%.1f%%", statistics.accuracy)),
                ("🀄", "Tiles Eliminated", "\(statistics.totalTilesEliminated)"),
                ("❌", "Total Misses", "\(statistics.totalMisses)")
            ]
        )
        contentStack.addArrangedSubview(performanceCard)
    }
    
    private func createStatCard(title: String, items: [(String, String, String)]) -> UIView {
        let card = UIStackView()
        card.axis = .vertical
        card.spacing = 12
        card.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        card.layer.cornerRadius = 15
        card.isLayoutMarginsRelativeArrangement = true
        card.layoutMargins = UIEdgeInsets(top: 15, left: 15, bottom: 15, right: 15)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = .white
        card.addArrangedSubview(titleLabel)
        
        for (icon, label, value) in items {
            let itemView = createStatItem(icon: icon, label: label, value: value)
            card.addArrangedSubview(itemView)
        }
        
        return card
    }
    
    private func createStatItem(icon: String, label: String, value: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.heightAnchor.constraint(equalToConstant: 30).isActive = true
        
        let iconLabel = UILabel()
        iconLabel.text = icon
        iconLabel.font = UIFont.systemFont(ofSize: 20)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(iconLabel)
        
        let nameLabel = UILabel()
        nameLabel.text = label
        nameLabel.font = UIFont.systemFont(ofSize: 16)
        nameLabel.textColor = .white
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(nameLabel)
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = UIFont.boldSystemFont(ofSize: 16)
        valueLabel.textColor = .systemYellow
        valueLabel.textAlignment = .right
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(valueLabel)
        
        NSLayoutConstraint.activate([
            iconLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            iconLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            nameLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 10),
            nameLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            valueLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            valueLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        
        return container
    }
    
    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
}
