# iOS 字幕遮挡器设计文档

**日期：** 2026-04-14  
**项目名称：** SubtitleMask  
**参考项目：** Subtitle_cover, oh-subtitle

---

## 1. 项目概述

### 1.1 产品目标

开发一款 iOS (iPhone) 字幕遮挡器应用，用户可以在观看视频时（如腾讯视频、爱奇艺、Netflix 等）使用悬浮遮挡框遮盖字幕，方便语言学习或无障碍观看。

### 1.2 核心功能

- 悬浮遮挡框，浮在其他视频应用上方
- 4 种遮挡效果可选（纯色半透明、高斯模糊、像素化、预设混合）
- 预设位置模板 + 手动拖动/缩放调整
- 三指手势快速隐藏/显示

### 1.3 非目标（MVP 范围）

- 多遮挡区域（仅支持单个）
- OCR 自动检测字幕位置
- 内置视频播放器
- 笔记、翻译等扩展功能

---

## 2. 技术架构

### 2.1 技术栈

- **平台：** iOS 16.0+
- **语言：** Swift 5.9+
- **UI 框架：** SwiftUI + UIKit 混合
- **图形渲染：** Core Image (CIFilter)
- **数据存储：** UserDefaults

### 2.2 应用架构

```
SubtitleMask/
├── App/
│   ├── SubtitleMaskApp.swift       # App 入口 (SwiftUI)
│   └── AppDelegate.swift           # 生命周期管理
├── Windows/
│   ├── OverlayWindow.swift         # 悬浮遮挡窗口
│   └── WindowManager.swift         # 窗口管理器
├── Views/
│   ├── MaskOverlayView.swift       # 遮挡视图主容器
│   ├── ControlBarView.swift        # 内嵌控制条
│   ├── ControlPanelView.swift      # 双击弹出菜单
│   └── PresetTemplatesView.swift   # 预设位置模板选择器
├── Components/
│   ├── MaskEffectView.swift        # 效果渲染视图（4 种 效果）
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

## 3. 核心组件设计

### 3.1 OverlayWindow.swift - 悬浮窗口层

```swift
class OverlayWindow: UIWindow {
    override var canBecomeFirstResponder: Bool { true }
    
    // 关键：设置窗口层级为状态栏之上
    var isOverlayVisible: Bool = false
    
    func showOverlay() {
        windowLevel = .statusBar + 2
        isHidden = false
    }
    
    func hideOverlay() {
        isHidden = true
    }
}
```

**设计要点：**
- `windowLevel = .statusBar + 2` 确保在所有应用之上
- 透明背景，只包含遮挡区域
- 支持跨场景保持（需处理 SceneDelegate）

### 3.2 MaskOverlayView.swift - 遮挡视图

```swift
struct MaskOverlayView: View {
    @State private var position: CGPoint
    @State private var size: CGSize
    @State private var effectType: MaskEffectType
    @State private var isHidden: Bool = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if !isHidden {
                    MaskEffectView(effectType: effectType)
                        .frame(width: size.width, height: size.height)
                        .position(x: position.x, y: position.y)
                    
                    ControlBarView()
                        .offset(y: size.height / 2 + 20)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
}
```

### 3.3 MaskEffectView.swift - 效果渲染

**4 种遮挡效果实现：**

```swift
enum MaskEffectType: String, CaseIterable {
    case solidSemiTransparent = "纯色半透明"
    case gaussianBlur = "高斯模糊"
    case pixelate = "像素化"
    case preset = "预设混合"
}

struct MaskEffectView: UIViewRepresentable {
    let effectType: MaskEffectType
    let settings: MaskSettings
    
    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleToFill
        return imageView
    }
    
    func updateUIView(_ uiView: UIImageView, context: Context) {
        let filter = CIFilter()
        
        switch effectType {
        case .solidSemiTransparent:
            // CIColorMonochrome + CIColorAlpha
            filter = CIFilter(name: "CIColorMonochrome")!
            filter.setValue(settings.color, forKey: "inputColor")
            filter.setValue(settings.opacity, forKey: "inputIntensity")
            
        case .gaussianBlur:
            // CIGaussianBlur
            filter = CIFilter(name: "CIGaussianBlur")!
            filter.setValue(settings.blurRadius, forKey: "inputRadius")
            
        case .pixelate:
            // CIPixelate
            filter = CIFilter(name: "CIPixelate")!
            filter.setValue(settings.pixelSize, forKey: "inputScale")
            
        case .preset:
            // 混合效果：轻微模糊 + 半透明
            filter = createPresetFilter()
        }
        
        uiView.layer.contents = context.outputImage(filter)
    }
}
```

### 3.4 GestureHandler.swift - 手势处理

```swift
class GestureHandler: ObservableObject {
    @Published var isHidden = false
    @Published var isControlPanelVisible = false
    
    // 拖动手势
    func makePanGesture(on view: MaskOverlayView) -> UIPanGestureRecognizer
    
    // 双击手势 - 弹出菜单
    func makeTapGesture() -> UITapGestureRecognizer
    
    // 三指点击 - 快速隐藏
    func makeThreeFingerTapGesture() -> UITapGestureRecognizer
}
```

---

## 4. 数据流

```
┌─────────────┐     ┌──────────────┐     ┌───────────────┐
│ 用户操作     │────▶│ GestureHandler│────▶│ MaskSettings  │
│ (拖拽/点击)  │     │ (手势处理)   │     │ (状态管理)    │
└─────────────┘     └──────────────┘     └───────┬───────┘
                                                  │
                                                  ▼
                                         ┌───────────────┐
                                         │ MaskEffectView│
                                         │ (效果渲染)     │
                                         └───────┬───────┘
                                                  │
                                                  ▼
                                         ┌───────────────┐
                                         │ SettingsService│
                                         │ (持久化保存)   │
                                         └───────────────┘
```

---

## 5. 数据模型

### 5.1 MaskSettings.swift

```swift
struct MaskSettings: Codable {
    var position: CGPoint      // 遮挡框中心位置
    var size: CGSize           // 遮挡框尺寸
    var effectType: MaskEffectType
    var opacity: CGFloat       // 0.15 - 1.0
    var color: UIColor         // 遮挡颜色
    var blurRadius: CGFloat    // 模糊半径
    var pixelSize: CGFloat     // 像素化粒度
    var presetTemplate: PresetTemplate
    
    static let `default` = MaskSettings(
        position: CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height - 80),
        size: CGSize(width: 340, height: 50),
        effectType: .solidSemiTransparent,
        opacity: 0.7,
        color: .black,
        blurRadius: 10,
        pixelSize: 20,
        presetTemplate: .bottomCenter
    )
}
```

### 5.2 PresetTemplate.swift

```swift
enum PresetTemplate: String, CaseIterable, Codable {
    case bottomCenter = "底部居中"
    case topCenter = "顶部居中"
    case bottomLeft = "底部居左"
    case bottomRight = "底部居右"
    case custom = "自定义"
    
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
}
```

---

## 6. 预设位置模板

| 模板 | 位置 | 适用场景 |
|------|------|----------|
| 底部居中 | 屏幕底部中央 | 大多数影视剧 |
| 顶部居中 | 屏幕顶部中央 | 某些综艺、新闻 |
| 底部居左 | 屏幕左下角 | 台标在右侧时 |
| 底部居右 | 屏幕右下角 | 台标在左侧时 |
| 自定义 | 用户拖动 | 特殊位置需求 |

---

## 7. 交互流程

### 7.1 启动流程

```
1. 用户打开 App
2. 显示主界面（控制板）
3. 用户点击"开启遮挡"
4. OverlayWindow 创建并显示
5. 遮挡框出现在上次位置或默认位置
6. 用户可以：
   - 拖动遮挡框调整位置
   - 拖动右下角调整大小
   - 点击控制条切换效果
   - 双击遮挡框打开详细设置
   - 三指点击快速隐藏/显示
```

### 7.2 设置持久化

```swift
class SettingsService {
    private let key = "MaskSettings"
    
    func save(_ settings: MaskSettings) {
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
    
    func load() -> MaskSettings {
        guard let data = UserDefaults.standard.data(forKey: key),
              let settings = try? JSONDecoder().decode(MaskSettings.self, from: data) else {
            return .default
        }
        return settings
    }
}
```

---

## 8. 技术难点与解决方案

### 8.1 悬浮窗层级问题

**问题：** iOS 不允许真正的系统级悬浮窗

**解决：** 使用 `UIWindow` 的 `windowLevel` 属性
```swift
windowLevel = .statusBar + 2  // 高于大多数应用窗口
```

**限制：** 可能无法覆盖某些全屏视频应用的覆盖层

### 8.2 跨应用保持

**问题：** 用户切换应用后遮挡框需要保持

**解决：** 使用多 Scene 架构，OverlayWindow 独立于主 App Scene

### 8.3 Core Image 性能

**问题：** 实时滤镜可能影响性能

**解决：** 
- 使用`UIImageView`缓存渲染结果
- 只在设置变化时重新渲染
- 使用硬件加速的`CAGraphicsImageRenderer`

---

## 9. 验收标准

- [ ] 遮挡框可以悬浮在视频应用上方
- [ ] 4 种遮挡效果正常工作
- [ ] 预设位置模板可选
- [ ] 拖拽、缩放流畅
- [ ] 三指手势快速隐藏/显示
- [ ] 设置重启后保持
- [ ] 支持 iOS 16.0+

---

## 10. 里程碑

### MVP（第一阶段）
- 基础悬浮遮挡功能
- 纯色半透明效果
- 预设位置模板
- 手动拖拽调整

### 第二阶段
- 4 种效果全部实现
- 双击弹出菜单
- 三指手势

### 第三阶段（可选）
- 更多自定义选项
- 触觉反馈优化
- 更多预设模板

---

**文档状态：** 已批准  
**下一步：** 调用 writing-plans 技能创建实现计划
