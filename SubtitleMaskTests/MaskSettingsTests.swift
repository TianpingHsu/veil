import XCTest
@testable import SubtitleMask

class MaskSettingsTests: XCTestCase {

    func testDefaultSettings() {
        let settings = MaskSettings()
        XCTAssertEqual(settings.effectType, .solidSemiTransparent)
        XCTAssertEqual(settings.opacity, 0.7)
        XCTAssertEqual(settings.presetTemplate, .bottomCenter)
    }

    func testSettingsCodable() throws {
        var original = MaskSettings()
        original.opacity = 0.5
        original.blurRadius = 15

        let encoder = JSONEncoder()
        let data = try encoder.encode(original)

        let decoder = JSONDecoder()
        let decoded = try decoder.decode(MaskSettings.self, from: data)

        XCTAssertEqual(original.effectType, decoded.effectType)
        XCTAssertEqual(original.opacity, decoded.opacity)
        XCTAssertEqual(original.blurRadius, decoded.blurRadius)
    }

    func testPresetTemplatePositions() {
        let bounds = CGRect(x: 0, y: 0, width: 390, height: 844)

        XCTAssertEqual(
            PresetTemplate.bottomCenter.defaultPosition(in: bounds),
            CGPoint(x: 195, y: 784)
        )
        XCTAssertEqual(
            PresetTemplate.topCenter.defaultPosition(in: bounds),
            CGPoint(x: 195, y: 100)
        )
        XCTAssertEqual(
            PresetTemplate.bottomLeft.defaultPosition(in: bounds),
            CGPoint(x: 97.5, y: 784)
        )
        XCTAssertEqual(
            PresetTemplate.bottomRight.defaultPosition(in: bounds),
            CGPoint(x: 292.5, y: 784)
        )
    }

    func testPresetTemplateSizes() {
        XCTAssertEqual(
            PresetTemplate.bottomCenter.defaultSize(),
            CGSize(width: 340, height: 50)
        )
        XCTAssertEqual(
            PresetTemplate.bottomLeft.defaultSize(),
            CGSize(width: 200, height: 50)
        )
    }

    func testMaskEffectTypeCases() {
        XCTAssertEqual(MaskEffectType.allCases.count, 4)
        XCTAssertEqual(MaskEffectType.solidSemiTransparent.rawValue, "纯色")
        XCTAssertEqual(MaskEffectType.gaussianBlur.rawValue, "模糊")
        XCTAssertEqual(MaskEffectType.pixelate.rawValue, "像素")
        XCTAssertEqual(MaskEffectType.preset.rawValue, "预设")
    }
}
