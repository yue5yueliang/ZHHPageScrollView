//
//  ZHHPageLayoutMetrics.swift
//  ZHHPageScrollView
//
//  Created by 桃色三岁 on 04/04/2026.
//  Copyright (c) 2026 桃色三岁. All rights reserved.
//

import UIKit

open class ZHHPageLayoutMetrics {
    /// 导航栏+状态栏高度
    public static var navigationBarHeight: CGFloat {
        statusBarFrame().size.height + 44.0
    }

    /// 获取状态栏区域
    /// - Returns: 状态栏对应的 `CGRect`
    open class func statusBarFrame() -> CGRect {
        let window = currentWindow()
        // iOS 15+ 优先从当前窗口场景读取状态栏区域，读取失败时使用兜底高度
        if let statusBarFrame = window?.windowScene?.statusBarManager?.statusBarFrame,
           statusBarFrame != .zero {
            return statusBarFrame
        }

        // 次选：使用顶部安全区高度
        if let safeAreaTop = window?.safeAreaInsets.top, safeAreaTop > 0 {
            return CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: safeAreaTop)
        }

        // 最终兜底：默认按 20 处理
        let statusBarH: CGFloat = 20.0
        return CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: statusBarH)
    }
    
    /// 获取当前可用窗口（前台场景优先）
    /// - Returns: 当前可用的 `UIWindow`，若无可用窗口则返回 `nil`
    fileprivate class func currentWindow() -> UIWindow? {
        // 优先级：前台场景 keyWindow -> 全场景 keyWindow -> 首个可用窗口
        let windowScenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        // 优先前台场景（active / inactive），避免取到后台场景窗口
        let activeScenes = windowScenes.filter {
            $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive
        }

        if let keyWindow = activeScenes.flatMap({ $0.windows }).first(where: { $0.isKeyWindow }) {
            return keyWindow
        }

        // 次选：所有场景中的 keyWindow
        if let keyWindow = windowScenes.flatMap({ $0.windows }).first(where: { $0.isKeyWindow }) {
            return keyWindow
        }

        // 最后兜底返回首个可用窗口
        return windowScenes.flatMap({ $0.windows }).first
    }
}
