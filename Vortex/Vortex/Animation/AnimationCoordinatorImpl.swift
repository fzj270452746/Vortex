//
//  AnimationCoordinatorImpl.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import UIKit

/// 动画协调器实现
class AnimationCoordinatorImpl: AnimationCoordinator {
    /// 单例实例
    static let shared = AnimationCoordinatorImpl()
    
    /// 粒子效果生成器
    private let particleGenerator: ParticleEffectGenerator
    
    /// 私有初始化方法
    private init() {
        self.particleGenerator = ParticleEffectGeneratorImpl()
        print("🎬 [AnimationCoordinator] 初始化")
    }
    
    // MARK: - AnimationCoordinator
    
    /// 执行麻将消除动画
    func animateTileElimination(_ tiles: [MahjongTileView], completion: @escaping () -> Void) {
        guard !tiles.isEmpty else {
            completion()
            return
        }
        
        print("💫 [AnimationCoordinator] 执行消除动画 - 数量: \(tiles.count)")
        
        let animationDuration: TimeInterval = 0.3
        var completedCount = 0
        let totalCount = tiles.count
        
        for (index, tile) in tiles.enumerated() {
            // 延迟动画以创建连锁效果
            let delay = Double(index) * 0.05
            
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                // 生成粒子效果
                if let superview = tile.superview {
                    self?.particleGenerator.generateParticleEffect(
                        .tileElimination,
                        at: tile.center,
                        in: superview
                    )
                }
                
                // 执行缩放消失动画
                UIView.animate(
                    withDuration: animationDuration,
                    delay: 0,
                    usingSpringWithDamping: 0.6,
                    initialSpringVelocity: 0.8,
                    options: [.curveEaseOut],
                    animations: {
                        tile.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
                        tile.alpha = 0
                        
                        // 添加旋转效果
                        tile.transform = tile.transform.rotated(by: .pi * 2)
                    },
                    completion: { _ in
                        tile.removeFromSuperview()
                        
                        completedCount += 1
                        if completedCount == totalCount {
                            completion()
                        }
                    }
                )
            }
        }
    }
    
    /// 执行分数增加动画
    func animateScoreIncrease(_ score: Int, at position: CGPoint) {
        print("✨ [AnimationCoordinator] 分数增加动画: +\(score)")
        
        // 这个方法在视图控制器中实现，因为需要访问视图层级
        // 这里只是记录日志
    }
    
    /// 执行游戏结束动画
    func animateGameOver(completion: @escaping () -> Void) {
        print("🎬 [AnimationCoordinator] 游戏结束动画")
        
        // 延迟执行完成回调
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            completion()
        }
    }
    
    // MARK: - 额外动画方法
    
    /// 执行按钮脉冲动画
    func animateButtonPulse(_ button: UIView, completion: (() -> Void)? = nil) {
        UIView.animate(
            withDuration: 0.1,
            animations: {
                button.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
            },
            completion: { _ in
                UIView.animate(
                    withDuration: 0.1,
                    animations: {
                        button.transform = .identity
                    },
                    completion: { _ in
                        completion?()
                    }
                )
            }
        )
    }
    
    /// 执行按钮震动动画
    func animateButtonShake(_ button: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.5
        animation.values = [-12, 12, -10, 10, -6, 6, -3, 3, 0]
        button.layer.add(animation, forKey: "shake")
    }
    
    /// 执行弹跳动画
    func animateBounce(_ view: UIView, completion: (() -> Void)? = nil) {
        UIView.animate(
            withDuration: 0.2,
            delay: 0,
            usingSpringWithDamping: 0.3,
            initialSpringVelocity: 0.8,
            options: [],
            animations: {
                view.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
            },
            completion: { _ in
                UIView.animate(
                    withDuration: 0.2,
                    animations: {
                        view.transform = .identity
                    },
                    completion: { _ in
                        completion?()
                    }
                )
            }
        )
    }
    
    /// 执行淡入动画
    func animateFadeIn(_ view: UIView, duration: TimeInterval = 0.3, completion: (() -> Void)? = nil) {
        view.alpha = 0
        UIView.animate(
            withDuration: duration,
            animations: {
                view.alpha = 1
            },
            completion: { _ in
                completion?()
            }
        )
    }
    
    /// 执行淡出动画
    func animateFadeOut(_ view: UIView, duration: TimeInterval = 0.3, completion: (() -> Void)? = nil) {
        UIView.animate(
            withDuration: duration,
            animations: {
                view.alpha = 0
            },
            completion: { _ in
                completion?()
            }
        )
    }
    
    /// 执行滑入动画
    func animateSlideIn(_ view: UIView, from direction: SlideDirection, duration: TimeInterval = 0.3) {
        let originalTransform = view.transform
        
        switch direction {
        case .left:
            view.transform = CGAffineTransform(translationX: -view.bounds.width, y: 0)
        case .right:
            view.transform = CGAffineTransform(translationX: view.bounds.width, y: 0)
        case .top:
            view.transform = CGAffineTransform(translationX: 0, y: -view.bounds.height)
        case .bottom:
            view.transform = CGAffineTransform(translationX: 0, y: view.bounds.height)
        }
        
        UIView.animate(
            withDuration: duration,
            delay: 0,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0.5,
            options: [],
            animations: {
                view.transform = originalTransform
            }
        )
    }
}

/// 滑动方向
enum SlideDirection {
    case left
    case right
    case top
    case bottom
}
