import SwiftUI

struct PresetTemplatesView: View {
    @EnvironmentObject var settingsService: SettingsService
    @Binding var isPresented: Bool
    let screenBounds: CGRect

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("预设位置")
                    .font(.headline)
                Spacer()
                Button("关闭") {
                    isPresented = false
                }
            }

            Divider()

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(PresetTemplate.allCases) { template in
                    Button {
                        settingsService.applyPreset(template, in: screenBounds)
                        isPresented = false
                    } label: {
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color.gray, lineWidth: 1)
                                    .frame(width: 80, height: 50)

                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.blue.opacity(0.5))
                                    .frame(
                                        width: 50,
                                        height: 10,
                                        alignment: templatePositionAlignment(for: template)
                                    )
                            }

                            Text(template.rawValue)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(settingsService.settings.presetTemplate == template ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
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

    private func templatePositionAlignment(for template: PresetTemplate) -> Alignment {
        switch template {
        case .bottomCenter: return .bottom
        case .topCenter: return .top
        case .bottomLeft: return .bottomLeading
        case .bottomRight: return .bottomTrailing
        case .custom: return .bottom
        }
    }
}
