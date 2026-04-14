import SwiftUI

struct ContentView: View {
    @EnvironmentObject var settingsService: SettingsService
    @StateObject private var windowManager = WindowManager(settingsService: SettingsService())
    @State private var showingControlPanel = false
    @State private var showingPresets = false

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Spacer()

                Image(systemName: "tv.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)

                Text("字幕遮挡器")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("点击下方按钮开启遮挡")
                    .foregroundColor(.secondary)

                Button {
                    windowManager.toggleOverlay()
                } label: {
                    HStack {
                        Image(systemName: windowManager.isOverlayVisible ? "checkmark.circle.fill" : "circle")
                        Text(windowManager.isOverlayVisible ? "遮挡已开启" : "开启遮挡")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(windowManager.isOverlayVisible ? Color.green : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.horizontal)

                HStack(spacing: 20) {
                    Button {
                        showingControlPanel = true
                    } label: {
                        VStack {
                            Image(systemName: "slider.horizontal.3")
                                .font(.title2)
                            Text("效果")
                                .font(.caption)
                        }
                        .frame(width: 80)
                    }

                    Button {
                        showingPresets = true
                    } label: {
                        VStack {
                            Image(systemName: "square.grid.2x2")
                                .font(.title2)
                            Text("位置")
                                .font(.caption)
                        }
                        .frame(width: 80)
                    }
                }
                .padding(.top, 20)

                Spacer()
            }
            .navigationTitle("主界面")
            .sheet(isPresented: $showingControlPanel) {
                ControlPanelView(
                    isPresented: $showingControlPanel
                )
                .environmentObject(settingsService)
                .environmentObject(GestureHandler())
            }
            .sheet(isPresented: $showingPresets) {
                PresetTemplatesView(
                    isPresented: $showingPresets,
                    screenBounds: UIScreen.main.bounds
                )
                .environmentObject(settingsService)
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SettingsService())
}
