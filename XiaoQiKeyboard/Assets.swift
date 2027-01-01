import UIKit
// 王文哲开发 · 内嵌素材解码（帧图+音效 base64 分片）
enum XiaoQiAssets {
    static var cache: [String: Data] = [:]
    static func data(_ name: String) -> Data? {
        if let d = cache[name] { return d }
        let parts = (xqAssetShard0() + xqAssetShard1() + xqAssetShard2() + xqAssetShard3() + xqAssetShard4() + xqAssetShard5() + xqAssetShard6() + xqAssetShard7() + xqAssetShard8() + xqAssetShard9() + xqAssetShard10() + xqAssetShard11() + xqAssetShard12() + xqAssetShard13() + xqAssetShard14() + xqAssetShard15() + xqAssetShard16() + xqAssetShard17() + xqAssetShard18() + xqAssetShard19() + xqAssetShard20() + xqAssetShard21() + xqAssetShard22() + xqAssetShard23() + xqAssetShard24() + xqAssetShard25() + xqAssetShard26() + xqAssetShard27() + xqAssetShard28() + xqAssetShard29() + xqAssetShard30() + xqAssetShard31() + xqAssetShard32() + xqAssetShard33() + xqAssetShard34() + xqAssetShard35() + xqAssetShard36() + xqAssetShard37() + xqAssetShard38() + xqAssetShard39() + xqAssetShard40() + xqAssetShard41() + xqAssetShard42() + xqAssetShard43() + xqAssetShard44() + xqAssetShard45() + xqAssetShard46()).filter { $0.0 == name }.sorted { $0.1 < $1.1 }
        guard !parts.isEmpty else { return nil }
        let b64 = parts.map { $0.2 }.joined()
        guard let d = Data(base64Encoded: b64) else { return nil }
        cache[name] = d
        return d
    }
    static func image(_ name: String) -> UIImage? {
        guard let d = data(name) else { return nil }
        return UIImage(data: d)
    }
}
