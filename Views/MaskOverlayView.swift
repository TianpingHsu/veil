import SwiftUI

struct MaskOverlayView: View {
    @EnvironmentObject var settingsService: SettingsService
    @ObservedObject var gestureHandler: GestureHandler

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if !gestureHandler.isHidden {
                    MaskEffectView(
                        effectType: settingsService.settings.effectType,
                        settings: settingsService.settings
                    )
                    .frame(
                        width: settingsService.settings.size.width,
                        height: settingsService.settings.size.height
                    )
                    .position(
                        x: settingsService.settings.position.x,
                        y: settingsService.settings.position.y
                    )

                    ControlBarView()
                        .position(
                            x: settingsService.settings.position.x,
                            y: settingsService.settings.position.y + settingsService.settings.size.height / 2 + 25
                        )
                        .opacity(gestureHandler.isControlPanelVisible ? 1 : 0)

                    ResizeHandleView { newSize in
                        settingsService.settings.size = newSize
                    }
                    .frame(
                        width: settingsService.settings.size.width,
                        height: settingsService.settings.size.height
                    )
                    .position(
                        x: settingsService.settings.position.x,
                        y: settingsService.settings.position.y
                    )
                    .opacity(gestureHandler.isControlPanelVisible ? 1 : 0.3)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
}
