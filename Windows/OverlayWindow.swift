import UIKit

class OverlayWindow: UIWindow {
    var isOverlayVisible: Bool = false

    override init(windowScene: UIWindowScene) {
        super.init(windowScene: windowScene)
        backgroundColor = .clear
        isUserInteractionEnabled = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func showOverlay() {
        windowLevel = .statusBar + 2
        isHidden = false
        isOverlayVisible = true
    }

    func hideOverlay() {
        isHidden = true
        isOverlayVisible = false
    }

    func toggleOverlay() {
        if isOverlayVisible {
            hideOverlay()
        } else {
            showOverlay()
        }
    }
}
