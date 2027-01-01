import UIKit
// 王文哲开发 · 小七真人帧动画：视频抽帧抠图，坐键盘上方长腿踩键
class XiaoQiGirlView: UIImageView {
    var frames: [UIImage] = []
    var idleTimer: Timer?
    var step = 0
    func loadFrames() {
        for i in 0..<12 {
            if let img = XiaoQiAssets.image(String(format: "girl_%02d", i)) { frames.append(img) }
        }
        if frames.isEmpty, let img = XiaoQiAssets.image("girl_idle_hd") { frames = [img] }
        image = frames.first
        contentMode = .scaleAspectFit
        isUserInteractionEnabled = false
    }
    func startIdle() {
        idleTimer?.invalidate()
        idleTimer = Timer.scheduledTimer(withTimeInterval: 2.4, repeats: true) { [weak self] _ in
            guard let s = self, s.frames.count > 11 else { return }
            s.step = (s.step + 1) % 2
            s.image = s.frames[s.step == 0 ? 0 : 11]
        }
    }
    // left=true 左腿踩左边键，false 右腿踩右边键
    func kick(left: Bool, isDelete: Bool) {
        guard frames.count > 7 else { return }
        let seq = isDelete ? [10, 0] : (left ? [6, 7, 0] : [3, 5, 0])
        for (i, idx) in seq.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.09) { [weak self] in
                self?.image = self?.frames[idx]
            }
        }
    }
}
