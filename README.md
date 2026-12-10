# ZHHPageScrollView

[![Version](https://img.shields.io/cocoapods/v/ZHHPageScrollView.svg?style=flat)](https://cocoapods.org/pods/ZHHPageScrollView)
[![License](https://img.shields.io/cocoapods/l/ZHHPageScrollView.svg?style=flat)](https://cocoapods.org/pods/ZHHPageScrollView)
[![Platform](https://img.shields.io/cocoapods/p/ZHHPageScrollView.svg?style=flat)](https://cocoapods.org/pods/ZHHPageScrollView)

仓库：[https://github.com/yue5yueliang/ZHHPageScrollView](https://github.com/yue5yueliang/ZHHPageScrollView)

一个 **分页联动滚动容器**：主表头、分段与多子列表一体滚动，**支持吸顶**与懒加载；适合「头图 + Tab + 多页列表」类首页、个人中心等结构。

**说明**：CocoaPods 模块名为 `ZHHPageScrollView`（`import ZHHPageScrollView`），核心类型仍为 `ZHHPageScrollView`、`ZHHPageScrollViewDelegate`、`ZHHPageListViewDelegate` 等，与原先 API 一致。

## 版本说明

- 当前版本基于 **Swift** 实现，需 **iOS 15.0+**、**Swift 5.0+**。

## 主要特性

- **分页联动**：主表头、分段栏、横向多页子列表纵向一体滚动，临界点切换主表 / 子列表滚动主导权。  
- **分段吸顶**：上滑至临界点后，分段区域吸顶，子列表继续滚动。  
- **懒加载列表**：按 Tab 按需创建列表，降低首屏负担。  
- **灵活容器**：横向列表容器支持 `UIScrollView` / `UICollectionView`（`ZHHPageListContainerType`）。  
- **易组合分段**：示例使用 [JXSegmentedView](https://github.com/pujiaxin33/JXSegmentedView)，库本身**不强制**依赖，可换任意分段控件。

## 截图展示

| Example 工程（透明导航栏 + 头图 + 分段 + 列表） | 业务场景参考（个人中心 + 吸顶 Tab + 内容区） |
| :---: | :---: |
| <img src="screenshots/example_demo_paging_sticky_header.png" alt="Example 分页吸顶演示" width="360" /> | <img src="screenshots/example_scene_profile_sticky_tabs.png" alt="个人中心等吸顶分页场景" width="360" /> |

## 系统要求

- iOS **15.0** 及以上  
- Swift **5.0** 及以上  
- Xcode 建议使用当前稳定版  

## 安装

### Swift Package Manager（推荐）

在 Xcode：**File → Add Package Dependencies…**，填入：

```text
https://github.com/yue5yueliang/ZHHPageScrollView.git
```

或在 `Package.swift` 中：

```swift
.package(url: "https://github.com/yue5yueliang/ZHHPageScrollView.git", from: "0.0.5")
```

依赖该产品：

```swift
.product(name: "ZHHPageScrollView", package: "ZHHPageScrollView")
```

### CocoaPods

> 说明：CocoaPods trunk 暂不推送新版本；已有工程可继续用本地 path / 已发布的旧版本。新集成优先使用 SPM。

在 `Podfile` 中添加（历史用法）：

```ruby
pod 'ZHHPageScrollView', '~> 0.0.5'
```

若**本地调试本仓库**，可在 Example 同级或按需调整路径：

```ruby
pod 'ZHHPageScrollView', :path => '../'
```

## 快速开始

```bash
git clone https://github.com/yue5yueliang/ZHHPageScrollView.git
cd ZHHPageScrollView/Example
pod install
open ZHHPageScrollView.xcworkspace
```

在 Xcode 中选择 Scheme **ZHHPageScrollView-Example** 运行。  

集成到自己的工程时：`import ZHHPageScrollView`，实现 `ZHHPageScrollViewDelegate` / `ZHHPageListViewDelegate`，创建 `ZHHPageScrollView(delegate:)` 后调用 `reloadData()`；具体可参考 Example 内 `ExampleDemoViewController` 与 `ExampleDemoViewController+PageScroll`。

## Author

桃色三岁，136769890@qq.com

## License

MIT，详见 [LICENSE](LICENSE)。
