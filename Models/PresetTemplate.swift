import Foundation
import CoreGraphics

enum PresetTemplate: String, CaseIterable, Codable, Identifiable {
    case bottomCenter = "底部居中"
    case topCenter = "顶部居中"
    case bottomLeft = "底部居左"
    case bottomRight = "底部居右"
    case custom = "自定义"

    var id: String { rawValue }

    func defaultPosition(in bounds: CGRect) -> CGPoint {
        switch self {
        case .bottomCenter:
            return CGPoint(x: bounds.width / 2, y: bounds.height - 60)
        case .topCenter:
            return CGPoint(x: bounds.width / 2, y: 100)
        case .bottomLeft:
            return CGPoint(x: bounds.width / 4, y: bounds.height - 60)
        case .bottomRight:
            return CGPoint(x: bounds.width * 3 / 4, y: bounds.height - 60)
        case .custom:
            return CGPoint(x: bounds.width / 2, y: bounds.height - 60)
        }
    }

    func defaultSize() -> CGSize {
        switch self {
        case .bottomCenter, .topCenter:
            return CGSize(width: 340, height: 50)
        case .bottomLeft, .bottomRight:
            return CGSize(width: 200, height: 50)
        case .custom:
            return CGSize(width: 340, height: 50)
        }
    }
}
