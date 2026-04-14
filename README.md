# SubtitleMask - iOS 字幕遮挡器

一款用于遮挡视频字幕的 iOS 应用，支持悬浮窗模式，可在观看视频时遮挡字幕。

## 功能特性

- **4 种遮挡效果**：纯色半透明、高斯模糊、像素化、预设混合
- **预设位置模板**：底部居中、顶部居中、底部居左、底部居右
- **手动调整**：支持拖动位置、缩放大小
- **三指手势**：快速隐藏/显示遮挡框
- **设置持久化**：自动保存上次使用状态

## 技术架构

- **平台**：iOS 16.0+
- **语言**：Swift 5.9+
- **UI 框架**：SwiftUI + UIKit 混合
- **图形渲染**：Core Image (CIFilter)
- **数据存储**：UserDefaults

## 项目结构

```
veil/            # 项目根目录
├── App/
│   ├── SubtitleMaskApp.swift    # App 入口
│   └── AppDelegate.swift        # 生命周期管理
├── Windows/
│   ├── OverlayWindow.swift      # 悬浮遮挡窗口
│   └── WindowManager.swift      # 窗口管理器
├── Views/
│   ├── ContentView.swift        # 主界面
│   ├── MaskOverlayView.swift    # 遮挡视图
│   ├── ControlBarView.swift     # 控制条
│   ├── ControlPanelView.swift   # 设置面板
│   └── PresetTemplatesView.swift # 预设模板
├── Components/
│   ├── MaskEffectView.swift     # 效果渲染
│   ├── ResizeHandleView.swift   # 缩放手柄
│   └── GestureHandler.swift     # 手势处理
├── Models/
│   ├── MaskSettings.swift       # 设置模型
│   ├── MaskEffectType.swift     # 效果类型
│   └── PresetTemplate.swift     # 预设模板
├── Services/
│   ├── SettingsService.swift    # 设置服务
│   └── HapticFeedbackService.swift # 触觉反馈
├── Utilities/
│   └── UIColorExtensions.swift  # 颜色扩展
├── Resources/
│   └── Assets.xcassets          # 资源文件
├── Info.plist                   # 配置文件
├── SubtitleMaskTests/
│   └── MaskSettingsTests.swift  # 单元测试
├── SubtitleMaskUITests/
│   └── SubtitleMaskUITests.swift # UI 测试
├── SubtitleMask.xcodeproj       # Xcode 项目
├── README.md                    # 项目说明
└── SETUP_GUIDE.md               # 设置指南
```

## 构建说明

### 系统要求

- macOS 13.0+
- Xcode 15.0+
- iOS 16.0+

### 构建步骤

1. 在 macOS 上打开项目：
   ```bash
   open SubtitleMask.xcodeproj
   ```

2. 在 Xcode 中选择目标设备（iPhone 模拟器或真机）

3. 点击运行按钮 (⌘R) 构建并运行

### 测试

运行单元测试：
```bash
xcodebuild test -scheme SubtitleMask -destination 'platform=iOS Simulator,name=iPhone 15'
```

## 使用说明

1. 打开 App，点击"开启遮挡"按钮
2. 遮挡框会悬浮在最上层
3. 切换到视频 App（如腾讯视频、爱奇艺等）
4. 拖动遮挡框到字幕位置
5. 通过控制条调整效果和透明度

### 手势操作

- **拖动**：按住遮挡框移动位置
- **缩放**：拖动右下角手柄调整大小
- **双击**：打开/关闭控制面板
- **三指点击**：快速隐藏/显示遮挡框

## 参考项目

- [Subtitle_cover](https://github.com/coldhair/Subtitle_cover) - Windows 字幕遮挡器
- [oh-subtitle](https://github.com/Surbowl/oh-subtitle) - 看剧学外语遮挡工具

## 设计文档

- [设计文档](docs/superpowers/specs/2026-04-14-ios-subtitle-mask-design.md)
- [实现计划](docs/superpowers/plans/2026-04-14-ios-subtitle-mask-implementation.md)

## License

MIT
