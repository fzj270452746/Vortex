//
//  InstructionalViewController.swift
//  Vortex
//
//  Created by Zhao on 2025/12/1.
//

import UIKit

class InstructionalViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let retreatButton = NavigationalRetreatButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUserInterface()
    }
}

// MARK: - UI Configuration
extension InstructionalViewController {
    private func configureUserInterface() {
        view.incorporateBackgroundImagery(imageName: "vortexiofImage", overlayTransparency: 0.3)
        
        fabricateRetreatButton()
        fabricateTitleLabel()
        fabricateScrollView()
        fabricateInstructions()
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
        titleLabel.text = "Game Instructions"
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
    
    private func fabricateScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 70),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.alignment = .fill
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }
    
    private func fabricateInstructions() {
        let sections = [
            InstructionSection(
                title: "Objective",
                content: "Eliminate descending mahjong tiles by tapping the corresponding number buttons before they reach the bottom line."
            ),
            InstructionSection(
                title: "Gameplay",
                content: "Tap number buttons (1-9) to eliminate matching tiles. Each tile is worth 10 points. Game ends when a tile crosses the yellow line."
            ),
            InstructionSection(
                title: "Game Modes",
                content: "Standard Mode: Normal orientation\nAngle Mode: Random rotation\nSpin Mode: Continuous rotation"
            )
        ]
        
        for section in sections {
            let card = createInstructionCard(section: section)
            contentStack.addArrangedSubview(card)
        }
    }
    
    private func createInstructionCard(section: InstructionSection) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        container.implementRoundedCorners(radius: 15)
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 10
        stackView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stackView)
        
        let titleLabel = UILabel()
        titleLabel.text = section.title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        stackView.addArrangedSubview(titleLabel)
        
        let contentLabel = UILabel()
        contentLabel.text = section.content
        contentLabel.font = UIFont.systemFont(ofSize: 16)
        contentLabel.textColor = UIColor.white.withAlphaComponent(0.9)
        contentLabel.numberOfLines = 0
        stackView.addArrangedSubview(contentLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: container.topAnchor, constant: 15),
            stackView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 15),
            stackView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -15),
            stackView.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -15)
        ])
        
        return container
    }
    
    @objc private func executeRetreat() {
        navigationController?.popViewController(animated: true)
    }
}

struct InstructionSection {
    let title: String
    let content: String
}

