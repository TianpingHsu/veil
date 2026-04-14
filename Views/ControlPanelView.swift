import SwiftUI

struct ControlPanelView: View {
    @EnvironmentObject var settingsService: SettingsService
    @ObservedObject var gestureHandler: GestureHandler
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("遮挡设置")
                    .font(.headline)
                Spacer()
                Button("关闭") {
                    isPresented = false
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("效果类型")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack(spacing: 12) {
                    ForEach(MaskEffectType.allCases) { effect in
                        Button {
                            settingsService.settings.effectType = effect
                        } label: {
                            VStack {
                                Image(systemName: effect.icon)
                                    .font(.title2)
                                Text(effect.rawValue)
                                    .font(.caption)
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(settingsService.settings.effectType == effect ? Color.blue.opacity(0.3) : Color.gray.opacity(0.2))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("透明度：\(Int(settingsService.settings.opacity * 100))%")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Slider(
                    value: Binding(
                        get: { Double(settingsService.settings.opacity) },
                        set: { settingsService.settings.opacity = CGFloat($0) }
                    ),
                    in: 0.15...1.0,
                    step: 0.05
                )
            }

            if settingsService.settings.effectType == .solidSemiTransparent {
                VStack(alignment: .leading, spacing: 8) {
                    Text("颜色")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    HStack(spacing: 8) {
                        ForEach([UIColor.black, UIColor.white, UIColor.gray], id: \.self) { color in
                            Button {
                                settingsService.settings.color = color
                            } label: {
                                Circle()
                                    .fill(Color(color))
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        Circle()
                                            .stroke(settingsService.settings.color == color ? Color.blue : Color.clear, lineWidth: 3)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            if settingsService.settings.effectType == .gaussianBlur {
                VStack(alignment: .leading, spacing: 8) {
                    Text("模糊强度：\(Int(settingsService.settings.blurRadius))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Slider(
                        value: Binding(
                            get: { Double(settingsService.settings.blurRadius) },
                            set: { settingsService.settings.blurRadius = CGFloat($0) }
                        ),
                        in: 1...50,
                        step: 1
                    )
                }
            } else if settingsService.settings.effectType == .pixelate {
                VStack(alignment: .leading, spacing: 8) {
                    Text("像素大小：\(Int(settingsService.settings.pixelSize))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Slider(
                        value: Binding(
                            get: { Double(settingsService.settings.pixelSize) },
                            set: { settingsService.settings.pixelSize = CGFloat($0) }
                        ),
                        in: 5...100,
                        step: 5
                    )
                }
            }

            Spacer()
        }
        .padding(20)
        .background(.background)
        .cornerRadius(16)
        .shadow(radius: 20)
        .padding(30)
    }
}
