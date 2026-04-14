# 在 macOS 上设置 Xcode 项目指南

由于本项目是在 Linux 环境下创建的源代码，需要在 macOS 上用 Xcode 重新创建项目文件。

## 快速设置步骤

### 方法一：直接使用 Xcode 项目（推荐）

本项目已包含完整的 Xcode 项目文件 (`SubtitleMask.xcodeproj`)，可以直接打开：

1. **打开项目**
   ```bash
   open SubtitleMask.xcodeproj
   ```

2. **选择目标设备**（iPhone 模拟器或真机）

3. **运行** (⌘R)

### 方法二：手动创建 Xcode 项目

如果需要重新创建项目：

1. **在 macOS 上打开 Xcode**

2. **创建新项目**
   - File → New → Project
   - 选择 "App" under iOS
   - 点击 Next

3. **配置项目**
   - Product Name: `SubtitleMask`
   - Team: 选择你的开发团队
   - Organization Identifier: 你的标识符 (如 `com.yourname`)
   - Interface: `SwiftUI`
   - Language: `Swift`
   - 取消勾选 "Use Core Data" 和 "Include Tests"
   - 点击 Next，选择保存位置（与 veil 目录同级）

4. **添加现有文件**
   - 右键点击项目导航器中的 `SubtitleMask` 文件夹
   - 选择 "Add Files to SubtitleMask..."
   - 导航到 veil 目录，选择所有文件夹：
     - `App/`
     - `Windows/`
     - `Views/`
     - `Components/`
     - `Models/`
     - `Services/`
     - `Utilities/`
     - `Resources/`
     - `Info.plist`
   - 确保勾选 "Copy items if needed"
   - 点击 Add

5. **添加测试文件**
   - 右键点击项目导航器
   - 选择 "Add Files to SubtitleMask..."
   - 选择 `SubtitleMaskTests/` 和 `SubtitleMaskUITests/` 文件夹

6. **配置 Info.plist**
   - 项目已包含配置好的 Info.plist

7. **构建并运行**
   - 选择目标设备（iPhone 模拟器或真机）
   - 点击运行按钮 (⌘R)

### 方法二：使用命令行创建

```bash
cd /path/to/SubtitleMask

# 使用 Xcode CLI 创建项目（需要 macOS）
xcodebuild -createProject \
  -destination ./SubtitleMask.xcodeproj \
  -name SubtitleMask \
  -template com.apple.dt.template.ios-uikit-swiftui
```

## 验证清单

- [ ] 项目成功编译无错误
- [ ] 单元测试通过
- [ ] UI 测试通过
- [ ] App 能在模拟器上运行
- [ ] 遮挡框能正常显示
- [ ] 4 种效果正常工作
- [ ] 拖拽和缩放流畅
- [ ] 设置能持久化保存

## 常见问题

### Q: 编译错误 "No such module"
A: 确保所有文件都已正确添加到项目中，并且 target membership 已勾选。

### Q: 遮挡框不显示
A: 检查 `windowLevel` 设置，确保为 `.statusBar + 2`。

### Q: 切换应用后遮挡框消失
A: 确保 `UIApplicationSupportsMultipleScenes` 已配置。

## 设计文档

- [设计文档](docs/superpowers/specs/2026-04-14-ios-subtitle-mask-design.md)
- [实现计划](docs/superpowers/plans/2026-04-14-ios-subtitle-mask-implementation.md)

## 联系

如有问题，请参考设计文档或实现计划。
