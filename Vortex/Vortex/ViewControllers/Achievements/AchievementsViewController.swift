//
//  AchievementsViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 成就视图控制器
class AchievementsViewController: UIViewController {
    /// 表格视图
    private let tableView = UITableView()
    
    /// 返回按钮
    private let backButton = NavigationalRetreatButton()
    
    /// 进度视图
    private let progressView = AchievementProgressView()
    
    /// 成就管理器
    private let achievementManager = AchievementManager.shared
    
    /// 成就列表
    private var achievements: [Achievement] = []
    
    // MARK: - 生命周期
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadAchievements()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadAchievements()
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
        titleLabel.text = "Achievements"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        // 进度视图
        progressView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(progressView)
        
        // 表格视图
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(AchievementCell.self, forCellReuseIdentifier: "AchievementCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 15),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            progressView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            progressView.heightAnchor.constraint(equalToConstant: 80),
            
            tableView.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: 15),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 15),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -15),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -15)
        ])
    }
    
    /// 加载成就
    private func loadAchievements() {
        achievements = achievementManager.getAllAchievements()
        
        // 更新进度
        let unlockedCount = achievements.filter { $0.isUnlocked }.count
        let totalPoints = achievementManager.totalPoints
        let percentage = achievementManager.completionPercentage
        
        progressView.updateProgress(
            unlockedCount: unlockedCount,
            totalCount: achievements.count,
            totalPoints: totalPoints,
            percentage: percentage
        )
        
        tableView.reloadData()
    }
    
    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - UITableViewDataSource
extension AchievementsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return achievements.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AchievementCell", for: indexPath) as! AchievementCell
        cell.configure(with: achievements[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate
extension AchievementsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 90
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let achievement = achievements[indexPath.row]
        showAchievementDetail(achievement)
    }
    
    private func showAchievementDetail(_ achievement: Achievement) {
        var message = achievement.description + "\n\n"
        message += "Points: \(achievement.points)\n"
        
        if achievement.isUnlocked, let date = achievement.unlockedDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            message += "Unlocked: \(formatter.string(from: date))"
        } else {
            message += "Status: Locked"
        }
        
        let alert = UIAlertController(
            title: achievement.title,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - 成就进度视图
/// 成就进度视图
class AchievementProgressView: UIView {
    private let progressLabel = UILabel()
    private let pointsLabel = UILabel()
    private let percentageLabel = UILabel()
    private let progressBar = UIProgressView(progressViewStyle: .default)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = UIColor.white.withAlphaComponent(0.15)
        layer.cornerRadius = 15
        
        // 进度标签
        progressLabel.font = UIFont.boldSystemFont(ofSize: 18)
        progressLabel.textColor = .white
        progressLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(progressLabel)
        
        // 点数标签
        pointsLabel.font = UIFont.systemFont(ofSize: 14)
        pointsLabel.textColor = .systemYellow
        pointsLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(pointsLabel)
        
        // 百分比标签
        percentageLabel.font = UIFont.boldSystemFont(ofSize: 24)
        percentageLabel.textColor = .systemGreen
        percentageLabel.textAlignment = .right
        percentageLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(percentageLabel)
        
        // 进度条
        progressBar.progressTintColor = .systemGreen
        progressBar.trackTintColor = UIColor.white.withAlphaComponent(0.2)
        progressBar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(progressBar)
        
        NSLayoutConstraint.activate([
            progressLabel.topAnchor.constraint(equalTo: topAnchor, constant: 15),
            progressLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            
            percentageLabel.centerYAnchor.constraint(equalTo: progressLabel.centerYAnchor),
            percentageLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
            
            pointsLabel.topAnchor.constraint(equalTo: progressLabel.bottomAnchor, constant: 5),
            pointsLabel.leadingAnchor.constraint(equalTo: progressLabel.leadingAnchor),
            
            progressBar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            progressBar.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
            progressBar.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -15),
            progressBar.heightAnchor.constraint(equalToConstant: 8)
        ])
    }
    
    func updateProgress(unlockedCount: Int, totalCount: Int, totalPoints: Int, percentage: Double) {
        progressLabel.text = "Unlocked: \(unlockedCount) / \(totalCount)"
        pointsLabel.text = "Total Points: \(totalPoints)"
        percentageLabel.text = String(format: "%.0f%%", percentage)
        progressBar.setProgress(Float(percentage / 100.0), animated: true)
    }
}

// MARK: - 成就单元格
/// 成就单元格
class AchievementCell: UITableViewCell {
    private let containerView = UIView()
    private let iconLabel = UILabel()
    private let titleLabel = UILabel()
    private let descLabel = UILabel()
    private let pointsLabel = UILabel()
    private let lockIcon = UIImageView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        containerView.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        containerView.layer.cornerRadius = 12
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)
        
        iconLabel.font = UIFont.systemFont(ofSize: 32)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(iconLabel)
        
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(titleLabel)
        
        descLabel.font = UIFont.systemFont(ofSize: 12)
        descLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        descLabel.numberOfLines = 2
        descLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(descLabel)
        
        pointsLabel.font = UIFont.boldSystemFont(ofSize: 14)
        pointsLabel.textColor = .systemYellow
        pointsLabel.textAlignment = .right
        pointsLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(pointsLabel)
        
        lockIcon.image = UIImage(systemName: "lock.fill")
        lockIcon.tintColor = .systemGray
        lockIcon.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(lockIcon)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),
            
            iconLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            iconLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 15),
            titleLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 15),
            titleLabel.trailingAnchor.constraint(equalTo: pointsLabel.leadingAnchor, constant: -10),
            
            descLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5),
            descLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            
            pointsLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            pointsLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            
            lockIcon.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            lockIcon.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            lockIcon.widthAnchor.constraint(equalToConstant: 24),
            lockIcon.heightAnchor.constraint(equalToConstant: 24)
        ])
    }
    
    func configure(with achievement: Achievement) {
        iconLabel.text = "🏆"
        titleLabel.text = achievement.title
        descLabel.text = achievement.description
        pointsLabel.text = "\(achievement.points)pts"
        
        if achievement.isUnlocked {
            containerView.alpha = 1.0
            lockIcon.isHidden = true
            pointsLabel.isHidden = false
            containerView.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.2)
        } else {
            containerView.alpha = 0.6
            lockIcon.isHidden = false
            pointsLabel.isHidden = true
            containerView.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        }
    }
}
