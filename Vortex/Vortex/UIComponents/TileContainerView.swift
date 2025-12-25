//
//  TileContainerView.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import UIKit

/// 麻将容器视图 - 管理麻将的显示区域
class TileContainerView: UIView {
    /// 背景图层
    private let backgroundImageView = UIImageView()
    
    /// 遮罩层
    private let overlayView = UIView()
    
    /// 粒子效果容器
    private let particleContainer = UIView()
    
    // MARK: - 初始化
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    /// 设置UI
    private func setupUI() {
        // 配置背景图片
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.frame = bounds
        backgroundImageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        insertSubview(backgroundImageView, at: 0)
        
        // 配置遮罩层
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.2)
        overlayView.frame = bounds
        overlayView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        insertSubview(overlayView, at: 1)
        
        // 配置粒子容器
        particleContainer.frame = bounds
        particleContainer.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        particleContainer.isUserInteractionEnabled = false
        addSubview(particleContainer)
        
        // 设置裁剪
        clipsToBounds = true
    }
    
    // MARK: - 公开方法
    
    /// 设置背景图片
    func setBackgroundImage(_ imageName: String, overlayAlpha: CGFloat = 0.2) {
        backgroundImageView.image = UIImage(named: imageName)
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(overlayAlpha)
    }
    
    /// 获取粒子容器
    var particleEffectContainer: UIView {
        return particleContainer
    }
    
    /// 应用主题
    func applyTheme(_ theme: GameTheme) {
        setBackgroundImage(theme.backgroundImageName, overlayAlpha: theme.backgroundOverlayAlpha)
    }
    
    /// 清除所有子视图（保留系统视图）
    func clearAllTiles() {
        for subview in subviews {
            if subview is MahjongTileView {
                subview.removeFromSuperview()
            }
        }
    }
}
