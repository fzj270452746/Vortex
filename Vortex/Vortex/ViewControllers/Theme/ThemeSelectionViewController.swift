//
//  ThemeSelectionViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 主题选择视图控制器
class ThemeSelectionViewController: UIViewController {
    private var collectionView: UICollectionView!
    private let backButton = NavigationalRetreatButton()
    private let themeManager = ThemeManager.shared
    private var themes: [GameTheme] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadThemes()
    }
    
    private func setupUI() {
        view.incorporateBackgroundImagery(imageName: "vortexiofImage", overlayTransparency: 0.3)
        
        backButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backButton)
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        
        let titleLabel = UILabel()
        titleLabel.text = "Themes"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 28)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 15
        layout.minimumLineSpacing = 15
        layout.sectionInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        
        let itemWidth = (view.bounds.width - 60) / 2
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth * 1.2)
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(ThemeCell.self, forCellWithReuseIdentifier: "ThemeCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
        
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 15),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            collectionView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    private func loadThemes() {
        themes = themeManager.getAllThemes()
        collectionView.reloadData()
    }
    
    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
}

extension ThemeSelectionViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return themes.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ThemeCell", for: indexPath) as! ThemeCell
        let theme = themes[indexPath.item]
        let isSelected = theme.id == themeManager.currentTheme.id
        cell.configure(with: theme, isSelected: isSelected)
        return cell
    }
}

extension ThemeSelectionViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let theme = themes[indexPath.item]
        
        guard theme.isUnlocked else {
            let alert = UIAlertController(title: "Theme Locked", message: "Complete achievements to unlock!", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        themeManager.applyTheme(theme)
        ServiceLocator.shared.audioService?.playSoundEffect(.success)
        ServiceLocator.shared.hapticService?.trigger(.success)
        collectionView.reloadData()
        view.incorporateBackgroundImagery(imageName: theme.backgroundImageName, overlayTransparency: theme.backgroundOverlayAlpha)
    }
}

class ThemeCell: UICollectionViewCell {
    private let containerView = UIView()
    private let previewView = UIView()
    private let nameLabel = UILabel()
    private let lockIcon = UIImageView()
    private let checkmarkIcon = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        containerView.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        containerView.layer.cornerRadius = 15
        containerView.layer.borderWidth = 2
        containerView.layer.borderColor = UIColor.clear.cgColor
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)
        
        previewView.layer.cornerRadius = 10
        previewView.layer.masksToBounds = true
        previewView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(previewView)
        
        nameLabel.font = UIFont.boldSystemFont(ofSize: 16)
        nameLabel.textColor = .white
        nameLabel.textAlignment = .center
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(nameLabel)
        
        lockIcon.image = UIImage(systemName: "lock.fill")
        lockIcon.tintColor = .systemGray
        lockIcon.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(lockIcon)
        
        checkmarkIcon.image = UIImage(systemName: "checkmark.circle.fill")
        checkmarkIcon.tintColor = .systemGreen
        checkmarkIcon.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(checkmarkIcon)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            previewView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 15),
            previewView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            previewView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            previewView.heightAnchor.constraint(equalTo: previewView.widthAnchor),
            
            nameLabel.topAnchor.constraint(equalTo: previewView.bottomAnchor, constant: 10),
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),
            
            lockIcon.centerXAnchor.constraint(equalTo: previewView.centerXAnchor),
            lockIcon.centerYAnchor.constraint(equalTo: previewView.centerYAnchor),
            
            checkmarkIcon.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
            checkmarkIcon.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10)
        ])
    }
    
    func configure(with theme: GameTheme, isSelected: Bool) {
        nameLabel.text = theme.name
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [theme.primaryColor.toUIColor.cgColor, theme.secondaryColor.toUIColor.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = previewView.bounds
        
        previewView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        previewView.layer.insertSublayer(gradientLayer, at: 0)
        
        lockIcon.isHidden = theme.isUnlocked
        previewView.alpha = theme.isUnlocked ? 1.0 : 0.5
        checkmarkIcon.isHidden = !isSelected
        containerView.layer.borderColor = isSelected ? UIColor.systemGreen.cgColor : UIColor.clear.cgColor
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if let gradientLayer = previewView.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = previewView.bounds
        }
    }
}
