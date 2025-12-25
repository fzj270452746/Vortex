//
//  AudioManager.swift
//  Vortex
//
//  Created by Zhao on 2025/12/10.
//

import Foundation
import AVFoundation

/// 音频管理器 - 负责管理游戏音效和背景音乐
class AudioManager: AudioService {
    /// 单例实例
    static let shared = AudioManager()
    
    /// 音效播放器池
    private var soundEffectPlayers: [SoundEffect: AVAudioPlayer] = [:]
    
    /// 背景音乐播放器
    private var musicPlayer: AVAudioPlayer?
    
    /// 音效音量
    private var soundEffectVolume: Float = 0.7
    
    /// 音乐音量
    private var musicVolume: Float = 0.5
    
    /// 是否启用音效
    private var soundEffectsEnabled: Bool = true
    
    /// 是否启用背景音乐
    private var musicEnabled: Bool = true
    
    /// 私有初始化方法
    private init() {
        print("🔊 [AudioManager] 初始化")
        configureAudioSession()
        loadAudioSettings()
    }
    
    /// 配置音频会话
    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            print("✅ [AudioManager] 音频会话配置成功")
        } catch {
            print("❌ [AudioManager] 音频会话配置失败: \(error)")
        }
    }
    
    /// 加载音频设置
    private func loadAudioSettings() {
        let config = GameConfigurationManager.shared.currentConfiguration
        soundEffectsEnabled = config.audioSettings.soundEffectsEnabled
        musicEnabled = config.audioSettings.musicEnabled
        soundEffectVolume = config.audioSettings.soundEffectVolume
        musicVolume = config.audioSettings.musicVolume
        
        print("📥 [AudioManager] 音频设置已加载")
        print("   音效: \(soundEffectsEnabled), 音量: \(soundEffectVolume)")
        print("   音乐: \(musicEnabled), 音量: \(musicVolume)")
    }
    
    // MARK: - AudioService
    
    /// 播放音效
    func playSoundEffect(_ soundEffect: SoundEffect) {
        guard soundEffectsEnabled else { return }
        
        // 在真实项目中，这里应该加载实际的音频文件
        // 由于这是示例代码，我们只打印日志
        print("🔊 [AudioManager] 播放音效: \(soundEffect.rawValue)")
        
        // 实际实现示例（需要音频文件）:
        /*
        if let player = soundEffectPlayers[soundEffect] {
            player.currentTime = 0
            player.volume = soundEffectVolume
            player.play()
        } else {
            // 加载音频文件
            if let url = Bundle.main.url(forResource: soundEffect.rawValue, withExtension: "mp3") {
                do {
                    let player = try AVAudioPlayer(contentsOf: url)
                    player.volume = soundEffectVolume
                    player.prepareToPlay()
                    player.play()
                    soundEffectPlayers[soundEffect] = player
                } catch {
                    print("❌ [AudioManager] 音效加载失败: \(error)")
                }
            }
        }
        */
    }
    
    /// 播放背景音乐
    func playBackgroundMusic(_ music: BackgroundMusic) {
        guard musicEnabled else { return }
        
        print("🎵 [AudioManager] 播放背景音乐: \(music.rawValue)")
        
        // 实际实现示例（需要音频文件）:
        /*
        if let url = Bundle.main.url(forResource: music.rawValue, withExtension: "mp3") {
            do {
                musicPlayer?.stop()
                musicPlayer = try AVAudioPlayer(contentsOf: url)
                musicPlayer?.volume = musicVolume
                musicPlayer?.numberOfLoops = -1  // 无限循环
                musicPlayer?.prepareToPlay()
                musicPlayer?.play()
            } catch {
                print("❌ [AudioManager] 背景音乐加载失败: \(error)")
            }
        }
        */
    }
    
    /// 停止背景音乐
    func stopBackgroundMusic() {
        musicPlayer?.stop()
        print("🔇 [AudioManager] 停止背景音乐")
    }
    
    /// 设置音效音量
    func setSoundEffectVolume(_ volume: Float) {
        soundEffectVolume = max(0.0, min(1.0, volume))
        
        // 更新所有音效播放器的音量
        for (_, player) in soundEffectPlayers {
            player.volume = soundEffectVolume
        }
        
        print("🔊 [AudioManager] 音效音量设置为: \(soundEffectVolume)")
    }
    
    /// 设置背景音乐音量
    func setMusicVolume(_ volume: Float) {
        musicVolume = max(0.0, min(1.0, volume))
        musicPlayer?.volume = musicVolume
        print("🎵 [AudioManager] 音乐音量设置为: \(musicVolume)")
    }
    
    // MARK: - 额外方法
    
    /// 启用/禁用音效
    func setSoundEffectsEnabled(_ enabled: Bool) {
        soundEffectsEnabled = enabled
        print("🔊 [AudioManager] 音效\(enabled ? "启用" : "禁用")")
    }
    
    /// 启用/禁用背景音乐
    func setMusicEnabled(_ enabled: Bool) {
        musicEnabled = enabled
        if !enabled {
            stopBackgroundMusic()
        }
        print("🎵 [AudioManager] 背景音乐\(enabled ? "启用" : "禁用")")
    }
    
    /// 暂停背景音乐
    func pauseBackgroundMusic() {
        musicPlayer?.pause()
        print("⏸️ [AudioManager] 暂停背景音乐")
    }
    
    /// 继续背景音乐
    func resumeBackgroundMusic() {
        musicPlayer?.play()
        print("▶️ [AudioManager] 继续背景音乐")
    }
}
