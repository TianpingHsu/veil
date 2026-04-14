import UIKit
import SwiftUI

class WindowManager: ObservableObject {
    @Published var isOverlayVisible: Bool = false

    private var overlayWindow: OverlayWindow?
    private var settingsService: SettingsService

    init(settingsService: SettingsService) {
        self.settingsService = settingsService
    }

    func setupOverlayWindow() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return
        }

        overlayWindow = OverlayWindow(windowScene: windowScene)

        let gestureHandler = GestureHandler()

        let hostingController = UIHostingController(
            rootView: MaskOverlayView(
                gestureHandler: gestureHandler
            )
            .environmentObject(settingsService)
            .environmentObject(gestureHandler)
            .environmentObject(self)
        )

        hostingController.view.backgroundColor = .clear
        hostingController.view.frame = overlayWindow?.bounds ?? .zero

        overlayWindow?.rootViewController = hostingController
        overlayWindow?.makeKeyAndVisible()
    }

    func showOverlay() {
        if overlayWindow == nil {
            setupOverlayWindow()
        }
        overlayWindow?.showOverlay()
        isOverlayVisible = true
    }

    func hideOverlay() {
        overlayWindow?.hideOverlay()
        isOverlayVisible = false
    }

    func toggleOverlay() {
        if isOverlayVisible {
            hideOverlay()
        } else {
            showOverlay()
        }
    }

    func findKeyWindow() -> UIWindow? {
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}
