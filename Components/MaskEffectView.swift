import SwiftUI
import UIKit
import CoreImage

struct MaskEffectView: UIViewRepresentable {
    let effectType: MaskEffectType
    let settings: MaskSettings

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleToFill
        imageView.isUserInteractionEnabled = false
        return imageView
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {
        let filter = createFilter(for: effectType, settings: settings)

        guard let outputImage = filter?.outputImage,
              let cgImage = context.ciContext.createCGImage(outputImage, from: outputImage.extent) else {
            return
        }

        uiView.image = UIImage(cgImage: cgImage)
    }

    private func createFilter(for effectType: MaskEffectType, settings: MaskSettings) -> CIFilter? {
        switch effectType {
        case .solidSemiTransparent:
            let filter = CIFilter(name: "CIColorMonochrome")
            filter?.setValue(settings.color.ciColor, forKey: kCIInputColorKey)
            filter?.setValue(min(max(settings.opacity, 0), 1), forKey: kCIInputIntensityKey)
            return filter

        case .gaussianBlur:
            return CIFilter(name: "CIGaussianBlur", parameters: [kCIInputRadiusKey: settings.blurRadius])

        case .pixelate:
            return CIFilter(name: "CIPixelate", parameters: [kCIInputScaleKey: settings.pixelSize])

        case .preset:
            return createPresetFilter(settings: settings)
        }
    }

    private func createPresetFilter(settings: MaskSettings) -> CIFilter? {
        let blurFilter = CIFilter(name: "CIGaussianBlur", parameters: [kCIInputRadiusKey: 5.0])
        return blurFilter
    }
}

extension MaskEffectView {
    var ciContext: CIContext {
        CIContext(options: [.useSoftwareRenderer: false])
    }
}

#Preview {
    MaskEffectView(
        effectType: .solidSemiTransparent,
        settings: MaskSettings()
    )
    .frame(width: 340, height: 50)
}
