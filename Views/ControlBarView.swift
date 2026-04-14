import SwiftUI

struct ControlBarView: View {
    @EnvironmentObject var settingsService: SettingsService
    @ObservedObject var gestureHandler: GestureHandler

    var body: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(MaskEffectType.allCases) { effect in
                    Button(effect.rawValue) {
                        settingsService.settings.effectType = effect
                    }
                }
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 14))
            }

            Spacer()

            Slider(
                value: Binding(
                    get: { Double(settingsService.settings.opacity) },
                    set: { settingsService.settings.opacity = CGFloat($0) }
                ),
                in: 0.15...1.0
            )
            .frame(width: 80)

            Spacer()

            Button {
                withAnimation {
                    gestureHandler.isHidden.toggle()
                }
            } label: {
                Image(systemName: gestureHandler.isHidden ? "eye.slash" : "eye")
                    .font(.system(size: 14))
            }
        }
        .padding(8)
        .background(.ultraThinMaterial)
        .cornerRadius(12)
        .shadow(radius: 4)
    }
}
