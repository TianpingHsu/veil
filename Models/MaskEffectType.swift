import Foundation

enum MaskEffectType: String, CaseIterable, Codable, Identifiable {
    case solidSemiTransparent = "纯色"
    case gaussianBlur = "模糊"
    case pixelate = "像素"
    case preset = "预设"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .solidSemiTransparent: return "fill"
        case .gaussianBlur: return "blur"
        case .pixelate: return "pixel"
        case .preset: return "sparkles"
        }
    }
}
