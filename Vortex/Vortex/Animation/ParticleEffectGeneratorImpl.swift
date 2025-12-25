//
//  ParticleEffectGeneratorImpl.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import UIKit

/// 粒子效果生成器实现
class ParticleEffectGeneratorImpl: ParticleEffectGenerator {
    
    /// 生成粒子效果
    func generateParticleEffect(_ type: ParticleEffectType, at position: CGPoint, in view: UIView) {
        switch type {
        case .tileElimination:
            generateTileEliminationEffect(at: position, in: view)
            
        case .scoreIncrease:
            generateScoreIncreaseEffect(at: position, in: view)
            
        case .combo:
            generateComboEffect(at: position, in: view)
            
        case .achievement:
            generateAchievementEffect(at: position, in: view)
            
        case .gameOver:
            generateGameOverEffect(at: position, in: view)
            
        case .powerUp:
            generatePowerUpEffect(at: position, in: view)
        }
    }
    
    // MARK: - 具体效果实现
    
    /// 麻将消除效果
    private func generateTileEliminationEffect(at position: CGPoint, in view: UIView) {
        let particleCount = 12
        let colors: [UIColor] = [
            .white,
            .systemYellow,
            .systemOrange,
            UIColor(white: 1.0, alpha: 0.8)
        ]
        
        for i in 0..<particleCount {
            let particle = createParticle(color: colors.randomElement()!)
            particle.center = position
            view.addSubview(particle)
            
            let angle = (CGFloat(i) / CGFloat(particleCount)) * 2 * .pi
            let radius: CGFloat = 50
            let endX = position.x + cos(angle) * radius
            let endY = position.y + sin(angle) * radius
            
            UIView.animate(
                withDuration: 0.4,
                delay: 0,
                options: [.curveEaseOut],
                animations: {
                    particle.center = CGPoint(x: endX, y: endY)
                    particle.alpha = 0
                    particle.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
                },
                completion: { _ in
                    particle.removeFromSuperview()
                }
            )
        }
    }
    
    /// 分数增加效果
    private func generateScoreIncreaseEffect(at position: CGPoint, in view: UIView) {
        let particleCount = 8
        let color = UIColor.systemGreen
        
        for i in 0..<particleCount {
            let particle = createParticle(color: color, size: 6)
            particle.center = position
            view.addSubview(particle)
            
            let angle = (CGFloat(i) / CGFloat(particleCount)) * 2 * .pi
            let radius: CGFloat = 30
            let endX = position.x + cos(angle) * radius
            let endY = position.y + sin(angle) * radius - 40
            
            UIView.animate(
                withDuration: 0.5,
                delay: 0,
                options: [.curveEaseOut],
                animations: {
                    particle.center = CGPoint(x: endX, y: endY)
                    particle.alpha = 0
                },
                completion: { _ in
                    particle.removeFromSuperview()
                }
            )
        }
    }
    
    /// 连击效果
    private func generateComboEffect(at position: CGPoint, in view: UIView) {
        let particleCount = 20
        let colors: [UIColor] = [
            .systemRed,
            .systemOrange,
            .systemYellow,
            .systemPink
        ]
        
        for i in 0..<particleCount {
            let particle = createParticle(color: colors.randomElement()!, size: 8)
            particle.center = position
            view.addSubview(particle)
            
            let angle = (CGFloat(i) / CGFloat(particleCount)) * 2 * .pi
            let radius = CGFloat.random(in: 40...80)
            let endX = position.x + cos(angle) * radius
            let endY = position.y + sin(angle) * radius
            
            UIView.animate(
                withDuration: 0.6,
                delay: Double(i) * 0.02,
                options: [.curveEaseOut],
                animations: {
                    particle.center = CGPoint(x: endX, y: endY)
                    particle.alpha = 0
                    particle.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
                },
                completion: { _ in
                    particle.removeFromSuperview()
                }
            )
        }
    }
    
    /// 成就效果
    private func generateAchievementEffect(at position: CGPoint, in view: UIView) {
        let particleCount = 30
        let colors: [UIColor] = [
            .systemGold,
            .systemYellow,
            .systemOrange
        ]
        
        for i in 0..<particleCount {
            let particle = createParticle(color: colors.randomElement()!, size: 10)
            particle.center = position
            view.addSubview(particle)
            
            let angle = (CGFloat(i) / CGFloat(particleCount)) * 2 * .pi
            let radius = CGFloat.random(in: 50...120)
            let endX = position.x + cos(angle) * radius
            let endY = position.y + sin(angle) * radius
            
            UIView.animate(
                withDuration: 0.8,
                delay: Double(i) * 0.01,
                options: [.curveEaseOut],
                animations: {
                    particle.center = CGPoint(x: endX, y: endY)
                    particle.alpha = 0
                    particle.transform = CGAffineTransform(rotationAngle: .pi * 2)
                },
                completion: { _ in
                    particle.removeFromSuperview()
                }
            )
        }
    }
    
    /// 游戏结束效果
    private func generateGameOverEffect(at position: CGPoint, in view: UIView) {
        let particleCount = 40
        let color = UIColor.systemRed
        
        for i in 0..<particleCount {
            let particle = createParticle(color: color.withAlphaComponent(0.8), size: 12)
            let randomX = CGFloat.random(in: 0...view.bounds.width)
            let randomY = CGFloat.random(in: 0...view.bounds.height)
            particle.center = CGPoint(x: randomX, y: randomY)
            particle.alpha = 0
            view.addSubview(particle)
            
            UIView.animate(
                withDuration: 1.0,
                delay: Double(i) * 0.02,
                options: [.curveEaseOut],
                animations: {
                    particle.alpha = 1
                    particle.center.y += 100
                    particle.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
                },
                completion: { _ in
                    UIView.animate(withDuration: 0.3) {
                        particle.alpha = 0
                    } completion: { _ in
                        particle.removeFromSuperview()
                    }
                }
            )
        }
    }
    
    /// 能量道具效果
    private func generatePowerUpEffect(at position: CGPoint, in view: UIView) {
        let particleCount = 16
        let colors: [UIColor] = [
            .systemBlue,
            .systemCyan,
            .systemTeal
        ]
        
        for i in 0..<particleCount {
            let particle = createParticle(color: colors.randomElement()!, size: 8)
            particle.center = position
            view.addSubview(particle)
            
            let angle = (CGFloat(i) / CGFloat(particleCount)) * 2 * .pi
            let radius: CGFloat = 60
            
            // 螺旋效果
            UIView.animate(
                withDuration: 0.7,
                delay: 0,
                options: [.curveEaseOut],
                animations: {
                    let spiralRadius = radius * (1 + CGFloat(i) * 0.1)
                    let endX = position.x + cos(angle) * spiralRadius
                    let endY = position.y + sin(angle) * spiralRadius
                    particle.center = CGPoint(x: endX, y: endY)
                    particle.alpha = 0
                    particle.transform = CGAffineTransform(rotationAngle: .pi * 4)
                },
                completion: { _ in
                    particle.removeFromSuperview()
                }
            )
        }
    }
    
    // MARK: - 辅助方法
    
    /// 创建粒子视图
    private func createParticle(color: UIColor, size: CGFloat = 8) -> UIView {
        let particle = UIView(frame: CGRect(x: 0, y: 0, width: size, height: size))
        particle.backgroundColor = color
        particle.layer.cornerRadius = size / 2
        particle.layer.masksToBounds = true
        
        // 添加发光效果
        particle.layer.shadowColor = color.cgColor
        particle.layer.shadowOffset = .zero
        particle.layer.shadowRadius = size / 2
        particle.layer.shadowOpacity = 0.8
        
        return particle
    }
}

// MARK: - UIColor 扩展
extension UIColor {
    /// 金色
    static var systemGold: UIColor {
        return UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
    }
}
