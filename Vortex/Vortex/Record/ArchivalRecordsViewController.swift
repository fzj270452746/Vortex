//
//  ArchivalRecordsViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/1.
//

import UIKit

class ArchivalRecordsViewController: UIViewController {
    
    private let tableView = UITableView()
    private let retreatButton = NavigationalRetreatButton()
    private let placeholderLabel = UILabel()
    private let deleteAllButton = UIButton()
    private var gameRecords: [GameArchiveEntry] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUserInterface()
        loadGameRecords()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadGameRecords()
    }
}

// MARK: - UI Configuration
extension ArchivalRecordsViewController {
    private func configureUserInterface() {
        view.incorporateBackgroundImagery(imageName: "vortexiofImage", overlayTransparency: 0.3)
        
        fabricateRetreatButton()
        fabricateTitleLabel()
        fabricateDeleteAllButton()
        fabricateTableView()
        fabricatePlaceholder()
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
    
    private func fabricateTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.text = "Records"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 15),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func fabricateDeleteAllButton() {
        deleteAllButton.setTitle("Clear All", for: .normal)
        deleteAllButton.setTitleColor(.white, for: .normal)
        deleteAllButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        deleteAllButton.backgroundColor = UIColor.systemRed.withAlphaComponent(0.7)
        deleteAllButton.implementRoundedCorners(radius: 15)
        deleteAllButton.translatesAutoresizingMaskIntoConstraints = false
        deleteAllButton.isHidden = true  // 初始隐藏
        view.addSubview(deleteAllButton)
        
        NSLayoutConstraint.activate([
            deleteAllButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            deleteAllButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -15),
            deleteAllButton.widthAnchor.constraint(equalToConstant: 85),
            deleteAllButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        deleteAllButton.addTarget(self, action: #selector(deleteAllRecordsRequested), for: .touchUpInside)
    }
    
    private func fabricateTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(ArchiveRecordCell.self, forCellReuseIdentifier: "ArchiveRecordCell")
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 70),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 15),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -15),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -15)
        ])
    }
    
    private func fabricatePlaceholder() {
        placeholderLabel.text = "No game records available.\nStart playing to create your first record!"
        placeholderLabel.font = UIFont.systemFont(ofSize: 18)
        placeholderLabel.textColor = .white
        placeholderLabel.textAlignment = .center
        placeholderLabel.numberOfLines = 0
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.isHidden = true
        view.addSubview(placeholderLabel)
        
        NSLayoutConstraint.activate([
            placeholderLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            placeholderLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            placeholderLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            placeholderLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    private func updatePlaceholderVisibility() {
        placeholderLabel.isHidden = !gameRecords.isEmpty
        tableView.isHidden = gameRecords.isEmpty
        deleteAllButton.isHidden = gameRecords.isEmpty  // 有记录时才显示删除按钮
    }
}

// MARK: - Data Management
extension ArchivalRecordsViewController {
    private func loadGameRecords() {
        gameRecords = ArchiveRepository.sharedInstance.retrieveAllRecords()
        tableView.reloadData()
        updatePlaceholderVisibility()
    }
    
    private func deleteRecord(at indexPath: IndexPath) {
        let record = gameRecords[indexPath.row]
        ArchiveRepository.sharedInstance.eradicateRecord(withIdentifier: record.uniqueIdentifier)
        gameRecords.remove(at: indexPath.row)
        tableView.deleteRows(at: [indexPath], with: .fade)
        updatePlaceholderVisibility()
    }
    
    @objc private func deleteAllRecordsRequested() {
        let alert = UIAlertController(
            title: "Clear All Records",
            message: "Are you sure you want to delete all game records? This action cannot be undone.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        alert.addAction(UIAlertAction(title: "Delete All", style: .destructive) { [weak self] _ in
            self?.executeDeleteAllRecords()
        })
        
        present(alert, animated: true)
    }
    
    private func executeDeleteAllRecords() {
        ArchiveRepository.sharedInstance.obliterateAllRecords()
        gameRecords.removeAll()
        tableView.reloadData()
        updatePlaceholderVisibility()
        
        // 显示删除成功的反馈
        let feedback = UINotificationFeedbackGenerator()
        feedback.notificationOccurred(.success)
    }
    
    @objc private func executeRetreat() {
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - UITableViewDataSource
extension ArchivalRecordsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return gameRecords.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ArchiveRecordCell", for: indexPath) as! ArchiveRecordCell
        cell.configure(with: gameRecords[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ArchivalRecordsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            deleteRecord(at: indexPath)
        }
    }
    
    func tableView(_ tableView: UITableView, titleForDeleteConfirmationButtonForRowAt indexPath: IndexPath) -> String? {
        return "Delete"
    }
}

// MARK: - Archive Record Cell
class ArchiveRecordCell: UITableViewCell {
    private let containerView = UIView()
    private let scoreLabel = UILabel()
    private let modeLabel = UILabel()
    private let dateLabel = UILabel()
    private let iconLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func configureCell() {
        backgroundColor = .clear
        selectionStyle = .none
        
        containerView.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        containerView.implementRoundedCorners(radius: 12)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)
        
        iconLabel.text = "🀄"
        iconLabel.font = UIFont.systemFont(ofSize: 40)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(iconLabel)
        
        scoreLabel.font = UIFont.boldSystemFont(ofSize: 24)
        scoreLabel.textColor = .white
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(scoreLabel)
        
        modeLabel.font = UIFont.systemFont(ofSize: 14)
        modeLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        modeLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(modeLabel)
        
        dateLabel.font = UIFont.systemFont(ofSize: 12)
        dateLabel.textColor = UIColor.white.withAlphaComponent(0.6)
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(dateLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),
            
            iconLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            iconLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            
            scoreLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 15),
            scoreLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 15),
            
            modeLabel.leadingAnchor.constraint(equalTo: scoreLabel.leadingAnchor),
            modeLabel.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 5),
            
            dateLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            dateLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
    }
    
    func configure(with record: GameArchiveEntry) {
        scoreLabel.text = "Score: \(record.finalTally)"
        modeLabel.text = record.modeDesignation
        
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        dateLabel.text = formatter.string(from: record.chronologicalTimestamp)
    }
}

