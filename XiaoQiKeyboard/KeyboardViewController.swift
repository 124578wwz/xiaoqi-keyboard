import UIKit
// 王文哲开发 · 小七键盘完整版：打字舒服第一，照微信输入法尺寸
// 键高54 字号23 间距6 圆角9 候选栏44首选粉 工具栏
class KeyboardViewController: UIInputViewController {
    let dict = XiaoQiDict()
    var mode = 0 // 0拼音26 1拼音9 2英文 3符号 4emoji
    var buffer = ""
    var t9groups: [String] = []
    var upper = false
    var girl: XiaoQiGirlView!
    var candidateScroll: UIScrollView!
    var candidateStack: UIStackView!
    var keysStack: UIStackView!
    var preview: UILabel!
    var deleteTimer: Timer?
    var spaceStartX: CGFloat = 0
    var spaceMoved = false
    let pink = UIColor(red: 0.91, green: 0.35, blue: 0.49, alpha: 1)
    let keyBg = UIColor.white
    let funcBg = UIColor(red: 0.78, green: 0.80, blue: 0.85, alpha: 1)
    override func viewDidLoad() {
        super.viewDidLoad()
        dict.load()
        view.backgroundColor = UIColor(red: 0.85, green: 0.87, blue: 0.91, alpha: 1)
        let root = UIStackView()
        root.axis = .vertical
        root.spacing = 6
        root.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(root)
        NSLayoutConstraint.activate([
            root.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            root.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            root.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            root.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -8),
            root.heightAnchor.constraint(equalToConstant: 336)
        ])
        // 工具栏
        let tool = UIStackView()
        tool.axis = .horizontal
        tool.spacing = 6
        tool.distribution = .fillEqually
        tool.heightAnchor.constraint(equalToConstant: 36).isActive = true
        for t in ["小七键盘", "音效", "震动", "人物", "隐藏"] { tool.addArrangedSubview(makeButton(t, font: 14, bg: funcBg)) }
        root.addArrangedSubview(tool)
        // 候选栏44
        candidateScroll = UIScrollView()
        candidateScroll.showsHorizontalScrollIndicator = false
        candidateScroll.heightAnchor.constraint(equalToConstant: 44).isActive = true
        candidateStack = UIStackView()
        candidateStack.axis = .horizontal
        candidateStack.spacing = 6
        candidateStack.translatesAutoresizingMaskIntoConstraints = false
        candidateScroll.addSubview(candidateStack)
        NSLayoutConstraint.activate([
            candidateStack.leadingAnchor.constraint(equalTo: candidateScroll.leadingAnchor, constant: 2),
            candidateStack.trailingAnchor.constraint(equalTo: candidateScroll.trailingAnchor, constant: -2),
            candidateStack.topAnchor.constraint(equalTo: candidateScroll.topAnchor),
            candidateStack.bottomAnchor.constraint(equalTo: candidateScroll.bottomAnchor),
            candidateStack.heightAnchor.constraint(equalTo: candidateScroll.heightAnchor)
        ])
        root.addArrangedSubview(candidateScroll)
        keysStack = UIStackView()
        keysStack.axis = .vertical
        keysStack.spacing = 6
        root.addArrangedSubview(keysStack)
        // 小七真人覆盖层：坐候选栏上方，长腿伸到键面，不挡触摸
        girl = XiaoQiGirlView()
        girl.loadFrames()
        girl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(girl)
        NSLayoutConstraint.activate([
            girl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            girl.topAnchor.constraint(equalTo: view.topAnchor, constant: -118),
            girl.widthAnchor.constraint(equalToConstant: 300),
            girl.heightAnchor.constraint(equalToConstant: 344)
        ])
        girl.startIdle()
        preview = UILabel()
        preview.textAlignment = .center
        preview.font = UIFont.boldSystemFont(ofSize: 30)
        preview.backgroundColor = UIColor.white
        preview.layer.cornerRadius = 10
        preview.layer.masksToBounds = true
        preview.isHidden = true
        view.addSubview(preview)
        buildKeys()
        refresh()
    }
    func makeButton(_ t: String, font: CGFloat = 23, bg: UIColor? = nil) -> UIButton {
        let b = UIButton(type: .custom)
        b.setTitle(t, for: .normal)
        b.setTitleColor(t == "发送" ? UIColor.white : UIColor.black, for: .normal)
        b.backgroundColor = t == "发送" ? pink : (bg ?? keyBg)
        b.layer.cornerRadius = 9
        b.layer.shadowColor = UIColor(red: 0.55, green: 0.58, blue: 0.64, alpha: 1).cgColor
        b.layer.shadowOffset = CGSize(width: 0, height: 1)
        b.layer.shadowOpacity = 0.6
        b.layer.shadowRadius = 0
        b.titleLabel?.font = UIFont.systemFont(ofSize: font)
        b.addTarget(self, action: #selector(touchDown(_:)), for: .touchDown)
        b.addTarget(self, action: #selector(tapped(_:)), for: .touchUpInside)
        b.addTarget(self, action: #selector(touchEnd(_:)), for: [.touchUpOutside, .touchCancel])
        if t == "⌫" {
            let lp = UILongPressGestureRecognizer(target: self, action: #selector(deleteLong(_:)))
            lp.minimumPressDuration = 0.35
            b.addGestureRecognizer(lp)
        }
        if t == "空格" {
            let pan = UIPanGestureRecognizer(target: self, action: #selector(spacePan(_:)))
            b.addGestureRecognizer(pan)
        }
        if t.count == 1, mode == 0 || mode == 2 {
            let lp = UILongPressGestureRecognizer(target: self, action: #selector(keyLong(_:)))
            lp.minimumPressDuration = 0.4
            b.addGestureRecognizer(lp)
        }
        return b
    }
    func row(_ keys: [String], font: CGFloat = 23) -> UIStackView {
        let h = UIStackView()
        h.axis = .horizontal
        h.spacing = 6
        h.distribution = .fillEqually
        h.heightAnchor.constraint(equalToConstant: 54).isActive = true
        for k in keys {
            let isFunc = ["⇧", "⌫", "123", "😀", "🌐", "拼音", "英文", "9键", "26键"].contains(k)
            h.addArrangedSubview(makeButton(k, font: font, bg: isFunc ? funcBg : nil))
        }
        return h
    }
    func buildKeys() {
        for v in keysStack.arrangedSubviews { v.removeFromSuperview() }
        switch mode {
        case 1:
            keysStack.addArrangedSubview(row(["ABC", "DEF", "GHI"], font: 20))
            keysStack.addArrangedSubview(row(["JKL", "MNO", "PQRS"], font: 20))
            keysStack.addArrangedSubview(row(["TUV", "WXYZ", "⌫"], font: 20))
        case 3:
            keysStack.addArrangedSubview(row(["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]))
            keysStack.addArrangedSubview(row(["-", "/", ":", ";", "(", ")", "¥", "&", "@", "“"]))
            keysStack.addArrangedSubview(row(["。", "，", "？", "！", "、", "…", "—", "·", "⌫"], font: 20))
        case 4:
            keysStack.addArrangedSubview(row(["😀", "😂", "🥰", "😘", "😍", "🤔", "😴", "🥺"], font: 26))
            keysStack.addArrangedSubview(row(["👍", "👏", "🙏", "💪", "🔥", "❤️", "🌸", "✨"], font: 26))
            keysStack.addArrangedSubview(row(["🐱", "🐶", "🍰", "☕", "🎵", "🌙", "⭐", "⌫"], font: 26))
        default:
            let r1 = ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"]
            let r2 = ["a", "s", "d", "f", "g", "h", "j", "k", "l"]
            let r3 = ["z", "x", "c", "v", "b", "n", "m"]
            keysStack.addArrangedSubview(row(upper ? r1.map { $0.uppercased() } : r1))
            keysStack.addArrangedSubview(row(upper ? r2.map { $0.uppercased() } : r2))
            let h = UIStackView()
            h.axis = .horizontal
            h.spacing = 6
            h.distribution = .fillEqually
            h.heightAnchor.constraint(equalToConstant: 54).isActive = true
            h.addArrangedSubview(makeButton("⇧", bg: funcBg))
            for k in (upper ? r3.map { $0.uppercased() } : r3) { h.addArrangedSubview(makeButton(k)) }
            h.addArrangedSubview(makeButton("⌫", bg: funcBg))
            keysStack.addArrangedSubview(h)
        }
        // 底行：123 表情 空格(宽) 地球 发送/换行
        let bottom = UIStackView()
        bottom.axis = .horizontal
        bottom.spacing = 6
        bottom.heightAnchor.constraint(equalToConstant: 54).isActive = true
        let b123 = makeButton(mode == 3 ? "拼音" : "123", font: 17, bg: funcBg)
        let bEmoji = makeButton(mode == 4 ? "拼音" : "😀", font: 20, bg: funcBg)
        let bSpace = makeButton("空格", font: 17)
        let bGlobe = makeButton("🌐", font: 20, bg: funcBg)
        let bMode = makeButton(mode == 2 ? "中文" : (mode == 1 ? "26键" : "9键"), font: 15, bg: funcBg)
        let ret = textDocumentProxy.returnKeyType
        let bSend = makeButton(ret == .send ? "发送" : "换行", font: 17, bg: ret == .send ? pink : funcBg)
        for b in [b123, bEmoji, bSpace, bGlobe, bMode, bSend] { bottom.addArrangedSubview(b) }
        bSpace.widthAnchor.constraint(equalTo: bottom.widthAnchor, multiplier: 0.34).isActive = true
        keysStack.addArrangedSubview(bottom)
    }
    func currentCandidates() -> [String] {
        if mode == 1 {
            if t9groups.isEmpty { return [] }
            var out: [String] = []
            for (k, v) in dict.map where k.count >= t9groups.count {
                var ok = true
                for (i, g) in t9groups.enumerated() {
                    if i >= k.count || !g.lowercased().contains(Array(k)[i]) { ok = false; break }
                }
                if ok { out += Array(v.prefix(2)) }
                if out.count > 40 { break }
            }
            var seen: [String] = []
            for c in out where !seen.contains(c) { seen.append(c) }
            return seen
        }
        return dict.candidates(buffer)
    }
    func refresh() {
        for v in candidateStack.arrangedSubviews { v.removeFromSuperview() }
        let cands = currentCandidates()
        if cands.isEmpty {
            let l = UILabel()
            l.text = buffer.isEmpty ? "小七键盘 · 王文哲开发" : buffer
            l.font = UIFont.systemFont(ofSize: 15)
            l.textColor = UIColor.darkGray
            candidateStack.addArrangedSubview(l)
        } else {
            if !buffer.isEmpty {
                let l = UILabel()
                l.text = buffer
                l.font = UIFont.systemFont(ofSize: 15)
                l.textColor = pink
                candidateStack.addArrangedSubview(l)
            }
            for (i, c) in cands.prefix(20).enumerated() {
                let b = UIButton(type: .custom)
                b.setTitle(c, for: .normal)
                b.setTitleColor(i == 0 ? UIColor.white : UIColor.black, for: .normal)
                b.backgroundColor = i == 0 ? pink : UIColor.white
                b.layer.cornerRadius = 8
                b.titleLabel?.font = UIFont.systemFont(ofSize: 19)
                b.contentEdgeInsets = UIEdgeInsets(top: 6, left: 14, bottom: 6, right: 14)
                b.addTarget(self, action: #selector(candidateTapped(_:)), for: .touchUpInside)
                candidateStack.addArrangedSubview(b)
            }
        }
        candidateScroll.setContentOffset(.zero, animated: false)
    }
    @objc func candidateTapped(_ s: UIButton) {
        textDocumentProxy.insertText(s.title(for: .normal) ?? "")
        buffer = ""
        t9groups = []
        XiaoQiSound.shared.play("select")
        refresh()
    }
    @objc func touchDown(_ s: UIButton) {
        UIView.animate(withDuration: 0.06) { s.transform = CGAffineTransform(scaleX: 0.94, y: 0.9) }
        let t = s.title(for: .normal) ?? ""
        if t.count == 1 {
            preview.text = t
            let c = s.convert(CGPoint(x: s.bounds.width / 2, y: -34), to: view)
            preview.frame = CGRect(x: c.x - 28, y: c.y - 30, width: 56, height: 60)
            preview.isHidden = false
        }
    }
    @objc func touchEnd(_ s: UIButton) {
        UIView.animate(withDuration: 0.08) { s.transform = .identity }
        preview.isHidden = true
    }
    @objc func deleteLong(_ g: UILongPressGestureRecognizer) {
        if g.state == .began {
            deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in self?.doDelete() }
        } else if g.state == .ended || g.state == .cancelled {
            deleteTimer?.invalidate()
        }
    }
    @objc func keyLong(_ g: UILongPressGestureRecognizer) {
        guard g.state == .began, let b = g.view as? UIButton else { return }
        let symbols = ["q": "1", "w": "2", "e": "3", "r": "4", "t": "5", "y": "6", "u": "7", "i": "8", "o": "9", "p": "0",
                       "a": "@", "s": "#", "d": "¥", "f": "%", "g": "&", "h": "*", "j": "-", "k": "+", "l": "="]
        if let sym = symbols[(b.title(for: .normal) ?? "").lowercased()] {
            textDocumentProxy.insertText(sym)
            buffer = ""
            refresh()
        }
    }
    @objc func spacePan(_ g: UIPanGestureRecognizer) {
        let x = g.location(in: view).x
        if g.state == .began { spaceStartX = x; spaceMoved = false }
        if g.state == .changed {
            let dx = x - spaceStartX
            if abs(dx) > 14 {
                textDocumentProxy.adjustTextPosition(byCharacterOffset: dx > 0 ? 1 : -1)
                spaceStartX = x
                spaceMoved = true
            }
        }
    }
    func doDelete() {
        if !buffer.isEmpty { buffer.removeLast() }
        else if !t9groups.isEmpty { t9groups.removeLast() }
        else { textDocumentProxy.deleteBackward() }
        XiaoQiSound.shared.play("delete")
        refresh()
    }
    @objc func tapped(_ s: UIButton) {
        touchEnd(s)
        let t = s.title(for: .normal) ?? ""
        let centerX = s.convert(CGPoint(x: s.bounds.width / 2, y: 0), to: view).x
        let left = centerX < view.bounds.width / 2
        if t != "空格" || !spaceMoved { girl.kick(left: left, isDelete: t == "⌫") }
        switch t {
        case "小七键盘": break
        case "音效":
            XiaoQiSound.shared.style = (XiaoQiSound.shared.style + 1) % 4
            XiaoQiSound.shared.enabled = XiaoQiSound.shared.style < 3
            XiaoQiSound.shared.key(left: left)
        case "震动": XiaoQiSound.shared.haptic = !XiaoQiSound.shared.haptic
        case "人物": girl.isHidden = !girl.isHidden
        case "隐藏": dismissKeyboard()
        case "🌐": advanceToNextInputMode()
        case "⇧": upper = !upper; buildKeys()
        case "123": mode = 3; buildKeys(); refresh()
        case "😀": mode = 4; buildKeys(); refresh()
        case "拼音", "中文": mode = 0; buffer = ""; t9groups = []; buildKeys(); refresh()
        case "英文": mode = 2; buffer = ""; buildKeys(); refresh()
        case "9键": mode = 1; buffer = ""; t9groups = []; buildKeys(); refresh()
        case "26键": mode = 0; t9groups = []; buildKeys(); refresh()
        case "⌫": doDelete()
        case "发送", "换行": textDocumentProxy.insertText("\n")
        case "空格":
            if spaceMoved { spaceMoved = false; break }
            let cands = currentCandidates()
            if (mode == 0 || mode == 1), let first = cands.first {
                textDocumentProxy.insertText(first)
                buffer = ""
                t9groups = []
            } else {
                textDocumentProxy.insertText(" ")
            }
            XiaoQiSound.shared.play("space")
            refresh()
        default:
            XiaoQiSound.shared.key(left: left)
            if mode == 2 || mode == 3 || mode == 4 {
                textDocumentProxy.insertText(t)
                if upper { upper = false; buildKeys() }
            } else if mode == 1 {
                t9groups.append(t)
                refresh()
            } else {
                buffer += t.lowercased()
                refresh()
            }
        }
    }
}
