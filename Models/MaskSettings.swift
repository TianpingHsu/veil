import Foundation
import CoreGraphics
import UIKit

struct MaskSettings: Codable {
    var positionX: CGFloat
    var positionY: CGFloat
    var width: CGFloat
    var height: CGFloat
    var effectType: MaskEffectType
    var opacity: CGFloat
    var colorR: Double
    var colorG: Double
    var colorB: Double
    var colorA: Double
    var blurRadius: CGFloat
    var pixelSize: CGFloat
    var presetTemplate: PresetTemplate
    var isHidden: Bool

    var position: CGPoint {
        get { CGPoint(x: positionX, y: positionY) }
        set { positionX = newValue.x; positionY = newValue.y }
    }

    var size: CGSize {
        get { CGSize(width: width, height: height) }
        set { width = newValue.width; height = newValue.height }
    }

    var color: UIColor {
        get { UIColor(red: CGFloat(colorR), green: CGFloat(colorG), blue: CGFloat(colorB), alpha: CGFloat(colorA)) }
        set {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            newValue.getRed(&r, green: &g, blue: &b, alpha: &a)
            colorR = Double(r)
            colorG = Double(g)
            colorB = Double(b)
            colorA = Double(a)
        }
    }

    static let `default` = MaskSettings(
        position: CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height - 80),
        size: CGSize(width: 340, height: 50),
        effectType: .solidSemiTransparent,
        opacity: 0.7,
        color: .black,
        blurRadius: 10,
        pixelSize: 20,
        presetTemplate: .bottomCenter,
        isHidden: false
    )

    init(
        position: CGPoint,
        size: CGSize,
        effectType: MaskEffectType,
        opacity: CGFloat,
        color: UIColor,
        blurRadius: CGFloat,
        pixelSize: CGFloat,
        presetTemplate: PresetTemplate,
        isHidden: Bool
    ) {
        self.positionX = position.x
        self.positionY = position.y
        self.width = size.width
        self.height = size.height
        self.effectType = effectType
        self.opacity = opacity
        self.blurRadius = blurRadius
        self.pixelSize = pixelSize
        self.presetTemplate = presetTemplate
        self.isHidden = isHidden
        self.color = color
    }

    init() {
        self.positionX = UIScreen.main.bounds.width / 2
        self.positionY = UIScreen.main.bounds.height - 80
        self.width = 340
        self.height = 50
        self.effectType = .solidSemiTransparent
        self.opacity = 0.7
        self.color = .black
        self.blurRadius = 10
        self.pixelSize = 20
        self.presetTemplate = .bottomCenter
        self.isHidden = false
    }

    enum CodingKeys: String, CodingKey {
        case positionX, positionY, width, height, effectType, opacity
        case colorR, colorG, colorB, colorA, blurRadius, pixelSize
        case presetTemplate, isHidden
    }
}
