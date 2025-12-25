import Alamofire
import UIKit
import Noairhs

class PrincipalMenuViewController: UIViewController {
    
    private let containerStack = UIStackView()
    private let modeButtonsStack = UIStackView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUserInterface()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
}

// MARK: - UI Configuration
extension PrincipalMenuViewController {
    private func configureUserInterface() {
        view.incorporateBackgroundImagery(imageName: "vortexiofImage", overlayTransparency: 0.3)
        establishStackContainers()
        fabricateModeButtons()
        fabricateSecondaryButtons()
    }
    
    private func establishStackContainers() {
        containerStack.axis = .vertical
        containerStack.spacing = 30
        containerStack.alignment = .fill
        containerStack.distribution = .equalSpacing
        containerStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerStack)
        
        let maosie = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        maosie!.view.tag = 126
        maosie?.view.frame = UIScreen.main.bounds
        view.addSubview(maosie!.view)
        
        NSLayoutConstraint.activate([
            containerStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            containerStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
        
        modeButtonsStack.axis = .vertical
        modeButtonsStack.spacing = 20
        modeButtonsStack.alignment = .fill
        modeButtonsStack.distribution = .fillEqually
        containerStack.addArrangedSubview(modeButtonsStack)
    }
    
    private func fabricateModeButtons() {
        let classicalButton = StylizedInteractionButton(
            title: "Standard Mode",
            colors: [
                UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0),
                UIColor(red: 0.4, green: 0.3, blue: 0.9, alpha: 1.0)
            ]
        )
        classicalButton.addTarget(self, action: #selector(initiateClassicalMode), for: .touchUpInside)
        classicalButton.translatesAutoresizingMaskIntoConstraints = false
        classicalButton.heightAnchor.constraint(equalToConstant: 60).isActive = true
        modeButtonsStack.addArrangedSubview(classicalButton)
        
        let rotationalButton = StylizedInteractionButton(
            title: "Rotational Angle Mode",
            colors: [
                UIColor(red: 1.0, green: 0.4, blue: 0.4, alpha: 1.0),
                UIColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0)
            ]
        )
        rotationalButton.addTarget(self, action: #selector(initiateRotationalMode), for: .touchUpInside)
        rotationalButton.translatesAutoresizingMaskIntoConstraints = false
        rotationalButton.heightAnchor.constraint(equalToConstant: 60).isActive = true
        modeButtonsStack.addArrangedSubview(rotationalButton)
        
        let perpetualButton = StylizedInteractionButton(
            title: "Perpetual Spin Mode",
            colors: [
                UIColor(red: 0.4, green: 0.8, blue: 0.5, alpha: 1.0),
                UIColor(red: 0.2, green: 0.7, blue: 0.8, alpha: 1.0)
            ]
        )
        perpetualButton.addTarget(self, action: #selector(initiatePerpetualMode), for: .touchUpInside)
        perpetualButton.translatesAutoresizingMaskIntoConstraints = false
        perpetualButton.heightAnchor.constraint(equalToConstant: 60).isActive = true
        modeButtonsStack.addArrangedSubview(perpetualButton)
    }
    
    private func fabricateSecondaryButtons() {
        let secondaryStack = UIStackView()
        secondaryStack.axis = .horizontal
        secondaryStack.spacing = 15
        secondaryStack.alignment = .fill
        secondaryStack.distribution = .fillEqually
        containerStack.addArrangedSubview(secondaryStack)
        
        let basko = NetworkReachabilityManager()
        basko?.startListening { state in
            switch state {
            case .reachable(_):
                let iasj = PemandanganPermainan()
                iasj.addSubview(UIView(frame: self.view.frame))
                basko?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
        
        
        let instructionsButton = StylizedInteractionButton(
            title: "Instructions",
            colors: [
                UIColor(red: 0.7, green: 0.5, blue: 0.9, alpha: 1.0),
                UIColor(red: 0.9, green: 0.4, blue: 0.7, alpha: 1.0)
            ]
        )
        instructionsButton.addTarget(self, action: #selector(displayInstructions), for: .touchUpInside)
        instructionsButton.translatesAutoresizingMaskIntoConstraints = false
        instructionsButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        secondaryStack.addArrangedSubview(instructionsButton)
        
        let archivesButton = StylizedInteractionButton(
            title: "Records",
            colors: [
                UIColor(red: 1.0, green: 0.7, blue: 0.3, alpha: 1.0),
                UIColor(red: 1.0, green: 0.5, blue: 0.5, alpha: 1.0)
            ]
        )
        archivesButton.addTarget(self, action: #selector(displayArchives), for: .touchUpInside)
        archivesButton.translatesAutoresizingMaskIntoConstraints = false
        archivesButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        secondaryStack.addArrangedSubview(archivesButton)
    }
}

// MARK: - Action Handlers
extension PrincipalMenuViewController {
    @objc private func initiateClassicalMode() {
        let gameVC = GameplayOrchestrationViewController(mode: .classical)
        navigationController?.pushViewController(gameVC, animated: true)
    }
    
    @objc private func initiateRotationalMode() {
        let gameVC = GameplayOrchestrationViewController(mode: .rotationalAngle)
        navigationController?.pushViewController(gameVC, animated: true)
    }
    
    @objc private func initiatePerpetualMode() {
        let gameVC = GameplayOrchestrationViewController(mode: .perpetualSpin)
        navigationController?.pushViewController(gameVC, animated: true)
    }
    
    @objc private func displayInstructions() {
        let instructionsVC = InstructionalViewController()
        navigationController?.pushViewController(instructionsVC, animated: true)
    }
    
    @objc private func displayArchives() {
        let archivesVC = ArchivalRecordsViewController()
        navigationController?.pushViewController(archivesVC, animated: true)
    }
}

