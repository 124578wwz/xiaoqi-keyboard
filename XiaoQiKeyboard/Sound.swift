import UIKit
import AVFoundation
// 王文哲开发 · 按键音三套 + 踩键声，可开关
class XiaoQiSound {
    static let shared = XiaoQiSound()
    var players: [String: AVAudioPlayer] = [:]
    var enabled: Bool {
        get { UserDefaults.standard.object(forKey: "xq_sound") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "xq_sound") }
    }
    var style: Int {
        get { UserDefaults.standard.integer(forKey: "xq_sound_style") }
        set { UserDefaults.standard.set(newValue, forKey: "xq_sound_style") }
    }
    var haptic: Bool {
        get { UserDefaults.standard.object(forKey: "xq_haptic") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "xq_haptic") }
    }
    func play(_ name: String) {
        guard enabled else { return }
        if players[name] == nil, let data = XiaoQiAssets.data(name) {
            players[name] = try? AVAudioPlayer(data: data)
            players[name]?.prepareToPlay()
        }
        players[name]?.currentTime = 0
        players[name]?.play()
    }
    func key(left: Bool) {
        play(["key_crisp", "key_soft", "key_mech"][style % 3])
        play(left ? "step_left" : "step_right")
        if haptic { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    }
}
