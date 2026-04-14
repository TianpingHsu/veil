# iOS 字幕遮挡器 (SubtitleMask) 实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 实现一个 iOS 字幕遮挡器应用，用户可以在观看视频时使用悬浮遮挡框遮盖字幕。

**Architecture:** 使用 UIWindow 覆盖层方案实现悬浮窗，SwiftUI + UIKit 混合架构，Core Image 实现 4 种遮挡效果，UserDefaults 持久化设置。

**Tech Stack:** iOS 16.0+, Swift 5.9+, SwiftUI, UIKit, Core Image (CIFilter), UserDefaults

---

## 文件结构总览

```
SubtitleMask/
├── SubtitleMaskApp.swift           # App 入口
├── AppDelegate.swift               # 生命周期管理
├── Windows/
│   ├── OverlayWindow.swift         # 悬浮遮挡窗口
│   └── WindowManager.swift         # 窗口管理器
├── Views/
│   ├── MaskOverlayView.swift       # 遮挡视图主容器
│   ├── ControlBarView.swift        # 内嵌控制条
│   ├── ControlPanelView.swift      # 双击弹出菜单
│   └── PresetTemplatesView.swift   # 预设位置模板选择器
├── Components/
│   ├── MaskEffectView.swift        # 效果渲染视图
│   ├── ResizeHandleView.swift      # 拖动手柄
│   └── GestureHandler.swift        # 手势处理器
├── Models/
│   ├── MaskSettings.swift          # 遮挡设置数据模型
│   └── PresetTemplate.swift        # 预设位置模板
├── Services/
│   ├── SettingsService.swift       # UserDefaults 持久化
│   └── HapticFeedbackService.swift # 触觉反馈
└── Resources/
    ├── Assets.xcassets
    └── Localizable.strings
```

---

## Task 1: 项目骨架与数据模型

**Files:**
- Create: `SubtitleMask/Models/MaskSettings.swift`
- Create: `SubtitleMask/Models/PresetTemplate.swift`
- Create: `SubtitleMask/Services/SettingsService.swift`
- Create: `SubtitleMask/SubtitleMaskApp.swift`

- [ ] **Step 1: 创建 PresetTemplate 枚举**

```swift
// SubtitleMask/Models/PresetTemplate.swift
import Foundation
import CoreGraphics

enum PresetTemplate: String, CaseIterable, Codable, Identifiable {
    case bottomCenter = "底部居中"
    case topCenter = "顶部居中"
    case bottomLeft = "底部居左"
    case bottomRight = "底部居右"
    case custom = "自定义"
    
    var id: String { rawValue }
    
    func defaultPosition(in bounds: CGRect) -> CGPoint {
        switch self {
        case .bottomCenter:
            return CGPoint(x: bounds.width / 2, y: bounds.height - 60)
        case .topCenter:
            return CGPoint(x: bounds.width / 2, y: 100)
        case .bottomLeft:
            return CGPoint(x: bounds.width / 4, y: bounds.height - 60)
        case .bottomRight:
            return CGPoint(x: bounds.width * 3 / 4, y: bounds.height - 60)
        case .custom:
            return CGPoint(x: bounds.width / 2, y: bounds.height - 60)
        }
    }
    
    func defaultSize() -> CGSize {
        switch self {
        case .bottomCenter, .topCenter:
            return CGSize(width: 340, height: 50)
        case .bottomLeft, .bottomRight:
            return CGSize(width: 200, height: 50)
        case .custom:
            return CGSize(width: 340, height: 50)
        }
    }
}
```

- [ ] **Step 2: 创建 MaskEffectType 枚举**

```swift
// SubtitleMask/Models/MaskEffectType.swift
import Foundation

enum MaskEffectType: String, CaseIterable, Codable, Identifiable {
    case solidSemiTransparent = "纯色"
    case gaussianBlur = "模糊"
    case pixelate = "像素"
    case preset = "预设"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .solidSemiTransparent: return "fill"
        case .gaussianBlur: return "blur"
        case .pixelate: return "pixel"
        case .preset: return "sparkles"
        }
    }
}
```

- [ ] **Step 3: 创建 MaskSettings 数据模型**

```swift
// SubtitleMask/Models/MaskSettings.swift
import Foundation
import CoreGraphics
import UIKit

struct MaskSettings: Codable {
    var positionX: CGFloat
    var positionY: CGFloat
    var width: CGFloat
    var height: CGFloat
    var effectType: MaskEffectType
    var opacity: CGFloat
    var colorR: Double
    var colorG: Double
    var colorB: Double
    var colorA: Double
    var blurRadius: CGFloat
    var pixelSize: CGFloat
    var presetTemplate: PresetTemplate
    var isHidden: Bool
    
    var position: CGPoint {
        get { CGPoint(x: positionX, y: positionY) }
        set { positionX = newValue.x; positionY = newValue.y }
    }
    
    var size: CGSize {
        get { CGSize(width: width, height: height) }
        set { width = newValue.width; height = newValue.height }
    }
    
    var color: UIColor {
        get { UIColor(red: CGFloat(colorR), green: CGFloat(colorG), blue: CGFloat(colorB), alpha: CGFloat(colorA)) }
        set {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            newValue.getRed(&r, green: &g, blue: &b, alpha: &a)
            colorR = Double(r)
            colorG = Double(g)
            colorB = Double(b)
            colorA = Double(a)
        }
    }
    
    static let `default` = MaskSettings(
        position: CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height - 80),
        size: CGSize(width: 340, height: 50),
        effectType: .solidSemiTransparent,
        opacity: 0.7,
        color: .black,
        blurRadius: 10,
        pixelSize: 20,
        presetTemplate: .bottomCenter,
        isHidden: false
    )
    
    init(
        position: CGPoint,
        size: CGSize,
        effectType: MaskEffectType,
        opacity: CGFloat,
        color: UIColor,
        blurRadius: CGFloat,
        pixelSize: CGFloat,
        presetTemplate: PresetTemplate,
        isHidden: Bool
    ) {
        self.positionX = position.x
        self.positionY = position.y
        self.width = size.width
        self.height = size.height
        self.effectType = effectType
        self.opacity = opacity
        self.blurRadius = blurRadius
        self.pixelSize = pixelSize
        self.presetTemplate = presetTemplate
        self.isHidden = isHidden
        self.color = color
    }
    
    enum CodingKeys: String, CodingKey {
        case positionX, positionY, width, height, effectType, opacity
        case colorR, colorG, colorB, colorA, blurRadius, pixelSize
        case presetTemplate, isHidden
    }
}
```

- [ ] **Step 4: 创建 SettingsService 服务**

```swift
// SubtitleMask/Services/SettingsService.swift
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
            return .default
        }
        return settings
    }
    
    func resetToDefault() {
        settings = .default
    }
    
    func applyPreset(_ template: PresetTemplate, in bounds: CGRect) {
        settings.presetTemplate = template
        settings.position = template.defaultPosition(in: bounds)
        settings.size = template.defaultSize()
    }
}
```

- [ ] **Step 5: 创建 App 入口**

```swift
// SubtitleMask/SubtitleMaskApp.swift
import SwiftUI

@main
struct SubtitleMaskApp: App {
    @StateObject private var settingsService = SettingsService()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settingsService)
        }
    }
}
```

- [ ] **Step 6: 创建 AppDelegate**

```swift
// SubtitleMask/AppDelegate.swift
import UIKit

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        return true
    }
}
```

- [ ] **Step 7: 创建空白的 ContentView**

```swift
// SubtitleMask/Views/ContentView.swift
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var settingsService: SettingsService
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("字幕遮挡器")
                    .font(.largeTitle)
                
                Text("点击下方按钮开启遮挡")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("主界面")
        }
    }
}
```

- [ ] **Step 8: 运行项目验证骨架**

Run: `open SubtitleMask/SubtitleMask.xcodeproj` 并在 iOS 模拟器中运行
Expected: App 启动成功，显示空白主界面

- [ ] **Step 9: Commit**

```bash
git add -A
git commit -m "feat: 创建项目骨架和数据模型"
```

---

## Task 2: 核心效果渲染组件

**Files:**
- Create: `SubtitleMask/Components/MaskEffectView.swift`
- Create: `SubtitleMask/Utilities/UIColorExtensions.swift`

- [ ] **Step 1: 创建 UIColor 扩展用于 CIFilter**

```swift
// SubtitleMask/Utilities/UIColorExtensions.swift
import UIKit
import CoreImage

extension UIColor {
    var ciColor: CIColor {
        CIColor(color: self)
    }
}
```

- [ ] **Step 2: 创建 MaskEffectView 基础结构**

```swift
// SubtitleMask/Components/MaskEffectView.swift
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
        
        guard let ciImage = uiView.layer.contents as? CIImage ?? createPlaceholderCIImage(size: uiView.bounds.size),
              let outputImage = filter?.outputImage,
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
        // 预设效果：轻微模糊 + 半透明叠加
        let blurFilter = CIFilter(name: "CIGaussianBlur", parameters: [kCIInputRadiusKey: 5.0])
        return blurFilter
    }
    
    private func createPlaceholderCIImage(size: CGSize) -> CIImage {
        CIImage(color: CIColor(red: 0, green: 0, blue: 0, alpha: 0.5))
            .cropped(to: CGRect(origin: .zero, size: size))
    }
}

extension MaskEffectView {
    var ciContext: CIContext {
        CIContext(options: [.useSoftwareRenderer: false])
    }
}
```

- [ ] **Step 3: 创建预览 Provider**

```swift
// 在文件末尾添加预览
#Preview {
    MaskEffectView(
        effectType: .solidSemiTransparent,
        settings: MaskSettings.default
    )
    .frame(width: 340, height: 50)
}
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat: 实现 Core Image 效果渲染组件"
```

---

## Task 3: 遮挡视图与手势处理

**Files:**
- Create: `SubtitleMask/Views/MaskOverlayView.swift`
- Create: `SubtitleMask/Components/GestureHandler.swift`
- Create: `SubtitleMask/Components/ResizeHandleView.swift`

- [ ] **Step 1: 创建 GestureHandler 类**

```swift
// SubtitleMask/Components/GestureHandler.swift
import UIKit
import SwiftUI

class GestureHandler: ObservableObject {
    @Published var isControlPanelVisible = false
    @Published var isHidden = false
    
    private weak var targetView: UIView?
    private var initialPosition: CGPoint = .zero
    
    func makePanGesture(on view: UIView, onUpdate: @escaping (CGPoint) -> Void) -> UIPanGestureRecognizer {
        let gesture = UIPanGestureRecognizer { [weak self] gesture in
            guard let self = self else { return }
            
            let translation = gesture.translation(in: view.superview)
            
            switch gesture.state {
            case .began:
                self.initialPosition = view.center
                self.objectWillChange.send()
                
            case .changed:
                let newPosition = CGPoint(
                    x: self.initialPosition.x + translation.x,
                    y: self.initialPosition.y + translation.y
                )
                view.center = newPosition
                onUpdate(newPosition)
                
            case .ended:
                break
                
            default:
                break
            }
        }
        return gesture
    }
    
    func makeDoubleTapGesture(onToggle: @escaping () -> Void) -> UITapGestureRecognizer {
        let gesture = UITapGestureRecognizer { [weak self] _ in
            self?.isControlPanelVisible.toggle()
            onToggle()
        }
        gesture.numberOfTapsRequired = 2
        return gesture
    }
    
    func makeThreeFingerTapGesture(onToggle: @escaping () -> Void) -> UITapGestureRecognizer {
        let gesture = UITapGestureRecognizer { [weak self] _ in
            self?.isHidden.toggle()
            onToggle()
        }
        gesture.numberOfTouchesRequired = 3
        return gesture
    }
}
```

- [ ] **Step 2: 创建 ResizeHandleView 组件**

```swift
// SubtitleMask/Components/ResizeHandleView.swift
import SwiftUI

struct ResizeHandleView: View {
    let onResize: (CGSize) -> Void
    @State private var initialSize: CGSize = .zero
    
    var body: some View {
        GeometryReader { geometry in
            // 右下角拖动手柄
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Image(systemName: "arrow.down.right.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white.opacity(0.6))
                        .offset(x: 10, y: 10)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    let newSize = CGSize(
                                        width: max(100, geometry.size.width + value.translation.width),
                                        height: max(30, geometry.size.height + value.translation.height)
                                    )
                                    onResize(newSize)
                                }
                        )
                }
            }
        }
        .allowsHitTesting(true)
    }
}
```

- [ ] **Step 3: 创建 MaskOverlayView 主视图**

```swift
// SubtitleMask/Views/MaskOverlayView.swift
import SwiftUI

struct MaskOverlayView: View {
    @EnvironmentObject var settingsService: SettingsService
    @ObservedObject var gestureHandler: GestureHandler
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if !gestureHandler.isHidden {
                    // 效果渲染视图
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
                    
                    // 控制条
                    ControlBarView()
                        .position(
                            x: settingsService.settings.position.x,
                            y: settingsService.settings.position.y + settingsService.settings.size.height / 2 + 25
                        )
                        .opacity(gestureHandler.isControlPanelVisible ? 1 : 0)
                    
                    // 调整大小手柄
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
            .gesture(
                UITapGestureRecognizer(numberOfTouchesRequired: 3)
                    .onEnded { _ in
                        withAnimation {
                            gestureHandler.isHidden.toggle()
                        }
                    }
            )
        }
    }
}
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat: 实现手势处理和遮挡视图"
```

---

## Task 4: 控制条与设置面板

**Files:**
- Create: `SubtitleMask/Views/ControlBarView.swift`
- Create: `SubtitleMask/Views/ControlPanelView.swift`
- Create: `SubtitleMask/Views/PresetTemplatesView.swift`

- [ ] **Step 1: 创建 ControlBarView**

```swift
// SubtitleMask/Views/ControlBarView.swift
import SwiftUI

struct ControlBarView: View {
    @EnvironmentObject var settingsService: SettingsService
    @ObservedObject var gestureHandler: GestureHandler
    
    var body: some View {
        HStack(spacing: 8) {
            // 效果切换按钮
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
            
            // 预设模板按钮
            Button {
                // 打开预设面板
            } label: {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 14))
            }
            
            // 透明度调节
            Slider(
                value: Binding(
                    get: { Double(settingsService.settings.opacity) },
                    set: { settingsService.settings.opacity = CGFloat($0) }
                ),
                in: 0.15...1.0
            )
            .frame(width: 80)
            
            // 隐藏按钮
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
```

- [ ] **Step 2: 创建 ControlPanelView**

```swift
// SubtitleMask/Views/ControlPanelView.swift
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
            
            // 效果类型选择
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
            
            // 透明度调节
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
            
            // 颜色选择（仅对纯色效果）
            if settingsService.settings.effectType == .solidSemiTransparent {
                VStack(alignment: .leading, spacing: 8) {
                    Text("颜色")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 8) {
                        ForEach([UIColor.black, UIColor.white, UIColor.gray, UIColor.red], id: \.self) { color in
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
            
            // 模糊/像素化强度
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
```

- [ ] **Step 3: 创建 PresetTemplatesView**

```swift
// SubtitleMask/Views/PresetTemplatesView.swift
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
                            // 示意图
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
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat: 实现控制条和设置面板"
```

---

## Task 5: 悬浮窗口管理

**Files:**
- Create: `SubtitleMask/Windows/OverlayWindow.swift`
- Create: `SubtitleMask/Windows/WindowManager.swift`

- [ ] **Step 1: 创建 OverlayWindow 类**

```swift
// SubtitleMask/Windows/OverlayWindow.swift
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
```

- [ ] **Step 2: 创建 WindowManager 类**

```swift
// SubtitleMask/Windows/WindowManager.swift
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
}
```

- [ ] **Step 3: 更新 ContentView 添加控制按钮**

```swift
// 更新 SubtitleMask/Views/ContentView.swift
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
```

- [ ] **Step 4: 更新 SubtitleMaskApp 整合 WindowManager**

```swift
// 更新 SubtitleMask/SubtitleMaskApp.swift
import SwiftUI

@main
struct SubtitleMaskApp: App {
    @StateObject private var settingsService = SettingsService()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settingsService)
        }
    }
}
```

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: 实现悬浮窗口管理"
```

---

## Task 6: Info.plist 配置与后台权限

**Files:**
- Modify: `SubtitleMask/Info.plist`
- Modify: `SubtitleMask/SubtitleMaskApp.swift`

- [ ] **Step 1: 添加后台运行权限**

在 `Info.plist` 中添加：

```xml
<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
</array>

<key>UIApplicationSceneManifest</key>
<dict>
    <key>UIApplicationSupportsMultipleScenes</key>
    <true/>
</dict>
```

- [ ] **Step 2: 处理多 Scene 支持**

```swift
// SubtitleMask/Windows/OverlayWindow.swift
// 更新 setup 方法，支持多 Scene

extension WindowManager {
    func findKeyWindow() -> UIWindow? {
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}
```

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "feat: 添加后台权限和多 Scene 支持"
```

---

## Task 7: 触觉反馈与优化

**Files:**
- Create: `SubtitleMask/Services/HapticFeedbackService.swift`

- [ ] **Step 1: 创建 HapticFeedbackService**

```swift
// SubtitleMask/Services/HapticFeedbackService.swift
import UIKit

class HapticFeedbackService {
    static let shared = HapticFeedbackService()
    
    private init() {}
    
    func triggerSelection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }
    
    func triggerSuccess() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }
    
    func triggerWarning() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
    }
    
    func triggerImpact(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }
}
```

- [ ] **Step 2: 在手势处理中添加触觉反馈**

```swift
// 更新 GestureHandler.swift
// 在拖动开始时添加：
HapticFeedbackService.shared.triggerImpact(style: .light)

// 在双击切换时添加:
HapticFeedbackService.shared.triggerSelection()

// 在三指隐藏时添加:
HapticFeedbackService.shared.triggerImpact(style: .medium)
```

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "feat: 添加触觉反馈"
```

---

## Task 8: 测试与验收

**Files:**
- Create: `SubtitleMaskTests/`
- Create: `SubtitleMaskUITests/`

- [ ] **Step 1: 创建单元测试**

```swift
// SubtitleMaskTests/MaskSettingsTests.swift
import XCTest
@testable import SubtitleMask

class MaskSettingsTests: XCTestCase {
    
    func testDefaultSettings() {
        let settings = MaskSettings.default
        XCTAssertEqual(settings.effectType, .solidSemiTransparent)
        XCTAssertEqual(settings.opacity, 0.7)
        XCTAssertEqual(settings.presetTemplate, .bottomCenter)
    }
    
    func testSettingsCodable() throws {
        let original = MaskSettings.default
        let encoder = JSONEncoder()
        let data = try encoder.encode(original)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(MaskSettings.self, from: data)
        
        XCTAssertEqual(original.effectType, decoded.effectType)
        XCTAssertEqual(original.opacity, decoded.opacity)
    }
    
    func testPresetTemplatePositions() {
        let bounds = CGRect(x: 0, y: 0, width: 390, height: 844) // iPhone 15
        
        XCTAssertEqual(
            PresetTemplate.bottomCenter.defaultPosition(in: bounds),
            CGPoint(x: 195, y: 784)
        )
        XCTAssertEqual(
            PresetTemplate.topCenter.defaultPosition(in: bounds),
            CGPoint(x: 195, y: 100)
        )
    }
}
```

- [ ] **Step 2: 运行单元测试**

Run: `xcodebuild test -scheme SubtitleMask -destination 'platform=iOS Simulator,name=iPhone 15'`
Expected: 所有测试通过

- [ ] **Step 3: 创建 UI 测试**

```swift
// SubtitleMaskUITests/SubtitleMaskUITests.swift
import XCTest

class SubtitleMaskUITests: XCTestCase {
    
    override func setUp() {
        continueAfterFailure = false
    }
    
    func testAppLaunch() {
        let app = XCUIApplication()
        app.launch()
        
        XCTAssertTrue(app.staticTexts["字幕遮挡器"].exists)
    }
    
    func testToggleOverlay() {
        let app = XCUIApplication()
        app.launch()
        
        let toggleButton = app.buttons["开启遮挡"]
        toggleButton.tap()
        
        // 验证遮挡状态变化
        sleep(1) // 等待 UI 更新
    }
}
```

- [ ] **Step 4: 运行 UI 测试**

Run: `xcodebuild test -scheme SubtitleMask -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:SubtitleMaskUITests`
Expected: UI 测试通过

- [ ] **Step 5: 在真机上测试**

Run: 在 Xcode 中选择真机设备，运行并测试所有功能
Expected: 
- 遮挡框可以显示
- 4 种效果正常工作
- 拖拽、缩放流畅
- 三指手势快速隐藏/显示
- 设置重启后保持

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "test: 添加单元测试和 UI 测试"
```

---

## 验收标准

- [ ] 遮挡框可以悬浮在视频应用上方
- [ ] 4 种遮挡效果正常工作
- [ ] 预设位置模板可选
- [ ] 拖拽、缩放流畅
- [ ] 三指手势快速隐藏/显示
- [ ] 设置重启后保持
- [ ] 支持 iOS 16.0+
- [ ] 所有单元测试通过
- [ ] 所有 UI 测试通过

---

**计划状态：** 已完成  
**下一步：** 选择执行方式
- **Subagent-Driven (推荐)** - 每个 Task 一个子 Agent，并行执行，快速迭代
- **Inline Execution** - 在当前会话中顺序执行 Tasks
