//
//  VortexUtilities.swift
//  Vortex
//
//  Created by Zhao on 2025/12/1.
//

import UIKit

// MARK: - UIView Extensions
extension UIView {
    func incorporateBackgroundImagery(imageName: String, overlayTransparency: CGFloat = 0.3) {
        let imageView = UIImageView(image: UIImage(named: imageName))
        imageView.contentMode = .scaleAspectFill
        imageView.frame = bounds
        imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        insertSubview(imageView, at: 0)
        
        let transparentOverlay = UIView(frame: bounds)
        transparentOverlay.backgroundColor = UIColor.black.withAlphaComponent(overlayTransparency)
        transparentOverlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        insertSubview(transparentOverlay, at: 1)
    }
    
    func implementRoundedCorners(radius: CGFloat, borderWidth: CGFloat = 0, borderColor: UIColor = .clear) {
        layer.cornerRadius = radius
        layer.masksToBounds = true
        layer.borderWidth = borderWidth
        layer.borderColor = borderColor.cgColor
    }
    
    func executeVibrateAnimation() {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.5
        animation.values = [-10, 10, -8, 8, -5, 5, 0]
        layer.add(animation, forKey: "shake")
    }
    
    func executePulseAnimation(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.1, animations: {
            self.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: 0.1, animations: {
                self.transform = .identity
            }) { _ in
                completion?()
            }
        }
    }
    
    func executeScaleDisappearance(duration: TimeInterval = 0.3, completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: duration, animations: {
            self.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
            self.alpha = 0
        }) { _ in
            self.removeFromSuperview()
            completion?()
        }
    }
}

// MARK: - UIColor Extensions
extension UIColor {
    static var spectrumColors: [UIColor] {
        return [
            UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0),   // Red
            UIColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0),   // Orange
            UIColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0),   // Yellow
            UIColor(red: 0.4, green: 0.8, blue: 0.4, alpha: 1.0),   // Green
            UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0),   // Blue
            UIColor(red: 0.5, green: 0.4, blue: 0.9, alpha: 1.0),   // Indigo
            UIColor(red: 0.8, green: 0.4, blue: 0.8, alpha: 1.0),   // Purple
            UIColor(red: 1.0, green: 0.4, blue: 0.7, alpha: 1.0),   // Pink
            UIColor(red: 0.6, green: 0.9, blue: 0.9, alpha: 1.0)    // Cyan
        ]
    }
    
    static func procureColorByIndex(_ index: Int) -> UIColor {
        let colors = spectrumColors
        return colors[index % colors.count]
    }
}

// MARK: - Custom Back Button
class NavigationalRetreatButton: UIButton {
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureAppearance()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func configureAppearance() {
        backgroundColor = UIColor.white.withAlphaComponent(0.2)
        implementRoundedCorners(radius: 20)
        
        let chevronConfiguration = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        let chevronImage = UIImage(systemName: "chevron.left", withConfiguration: chevronConfiguration)
        setImage(chevronImage, for: .normal)
        tintColor = .white
        
        layer.borderWidth = 1.5
        layer.borderColor = UIColor.white.withAlphaComponent(0.5).cgColor
        
        contentEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
    }
    
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.alpha = self.isHighlighted ? 0.6 : 1.0
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.95, y: 0.95) : .identity
            }
        }
    }
}

// MARK: - Stylized Button
class StylizedInteractionButton: UIButton {
    private let gradientLayer = CAGradientLayer()
    
    init(title: String, colors: [UIColor]) {
        super.init(frame: .zero)
        configureButton(title: title, colors: colors)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func configureButton(title: String, colors: [UIColor]) {
        setTitle(title, for: .normal)
        setTitleColor(.white, for: .normal)
        titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        
        gradientLayer.colors = colors.map { $0.cgColor }
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        layer.insertSublayer(gradientLayer, at: 0)
        
        implementRoundedCorners(radius: 15)
        
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.3
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
    
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.95, y: 0.95) : .identity
            }
        }
    }
}

