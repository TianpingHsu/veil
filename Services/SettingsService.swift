import Foundation

class SettingsService: ObservableObject {
    private let settingsKey = "MaskSettings"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    @Published var settings: MaskSettings {
        didSet {
            save()
        }
    }

    init() {
        self.settings = load()
    }

    private func save() {
        if let encoded = try? encoder.encode(settings) {
            UserDefaults.standard.set(encoded, forKey: settingsKey)
        }
    }

    private func load() -> MaskSettings {
        guard let data = UserDefaults.standard.data(forKey: settingsKey),
              let settings = try? decoder.decode(MaskSettings.self, from: data) else {
            return MaskSettings()
        }
        return settings
    }

    func resetToDefault() {
        settings = MaskSettings()
    }

    func applyPreset(_ template: PresetTemplate, in bounds: CGRect) {
        settings.presetTemplate = template
        settings.position = template.defaultPosition(in: bounds)
        settings.size = template.defaultSize()
    }
}
