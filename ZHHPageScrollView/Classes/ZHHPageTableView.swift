//
//  ZHHPageTableView.swift
//  ZHHPageScrollView
//
//  Created by 桃色三岁 on 04/04/2026.
//  Copyright (c) 2026 桃色三岁. All rights reserved.
//

import UIKit

/// 主表手势决策代理：允许外部接管手势开始与同时识别策略
@objc public protocol ZHHPageTableViewGestureDelegate: NSObjectProtocol {
    
    /// 手势开始前回调，可用于外部拦截手势
    @objc optional func pageTableView(_ tableView: ZHHPageTableView, gestureRecognizerShouldBegin gestureRecognizer: UIGestureRecognizer) -> Bool
    
    /// 手势同时识别回调，可用于外部统一处理手势冲突策略
    @objc optional func pageTableView(_ tableView: ZHHPageTableView, gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool
}

open class ZHHPageTableView: UITableView {
    /// 外部手势代理，优先级高于内部默认手势处理逻辑
    open weak var gestureDelegate: ZHHPageTableViewGestureDelegate?
    
    /// 竖滑时是否取消 `UIControl` 跟踪，交给主表滚动
    ///
    /// 头部按钮区常开 `delaysContentTouches = false` 以即时高亮；默认 `true` 时，
    /// 在控件上竖滑会取消按钮跟踪并触发主表滚动（如下拉刷新）。不需要时设为 `false`。
    open var cancelsTouchesInControlsWhenDragging: Bool = true
    
    /// 横向滚动列表集合，用于识别并规避横竖滑动手势冲突
    open var horizontalScrollViewList: [UIScrollView]? {
        didSet {
            // 缓存横向列表的对象标识，避免每次手势判断都做线性遍历
            horizontalScrollViewIdentifierSet = Set(horizontalScrollViewList?.map { ObjectIdentifier($0) } ?? [])
        }
    }
    
    /// 横向列表对象标识缓存，用于快速判断手势视图是否属于横向列表
    private var horizontalScrollViewIdentifierSet = Set<ObjectIdentifier>()

    public override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        // 允许滚动取消控件跟踪（与 cancelsTouchesInControlsWhenDragging 配合）
        canCancelContentTouches = true
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        canCancelContentTouches = true
    }

    /// 控件上开始拖拽时取消按钮跟踪，让主表接管竖滑
    open override func touchesShouldCancel(in view: UIView) -> Bool {
        if cancelsTouchesInControlsWhenDragging, view is UIControl {
            return true
        }
        return super.touchesShouldCancel(in: view)
    }
}

// MARK: - UIGestureRecognizerDelegate

extension ZHHPageTableView: UIGestureRecognizerDelegate {

    /// 手势开始前回调
    /// - Parameter gestureRecognizer: 当前准备开始识别的手势
    /// - Returns: `true` 表示允许开始识别，`false` 表示拦截
    /// - Note: 对齐 GKPageTableView——有代理走代理，否则默认允许；不做 velocity 方向锁
    open override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if let result = gestureDelegate?.pageTableView?(self, gestureRecognizerShouldBegin: gestureRecognizer) {
            return result
        }
        return true
    }
    
    /// 是否允许两个手势同时识别
    /// - Parameters:
    ///   - gestureRecognizer: 当前手势
    ///   - otherGestureRecognizer: 另一个候选手势
    /// - Returns: `true` 表示允许同时识别，`false` 表示不允许
    /// - Note:
    ///   1. 外部代理有实现时，直接以外部结果为准
    ///   2. 命中横向列表手势时强制返回 `false`，避免横竖手势冲突
    ///   3. 其余场景下，仅当两者都来自 `UIScrollView` 时才允许同时识别
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if let result = gestureDelegate?.pageTableView?(self, gestureRecognizer: gestureRecognizer, shouldRecognizeSimultaneouslyWith: otherGestureRecognizer) {
            return result
        }
        
        // 横向列表手势不允许与主表同时识别，避免横竖手势冲突
        if isHorizontalListGesture(gestureRecognizer, otherGestureRecognizer) { return false }
        
        return gestureRecognizer.view?.isKind(of: UIScrollView.self) ?? false && otherGestureRecognizer.view?.isKind(of: UIScrollView.self) ?? false
    }
}

// MARK: - Private

private extension ZHHPageTableView {
    /// 判断两个手势是否命中横向列表
    /// - Parameters:
    ///   - gestureRecognizer: 当前手势
    ///   - otherGestureRecognizer: 另一个手势
    /// - Returns: 只要任一手势来自 horizontalScrollViewList 中的视图，就返回 `true`
    func isHorizontalListGesture(_ gestureRecognizer: UIGestureRecognizer, _ otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        // 任一手势命中横向列表，都认为是横向列表手势冲突场景
        if let gestureView = gestureRecognizer.view,
           horizontalScrollViewIdentifierSet.contains(ObjectIdentifier(gestureView)) {
            return true
        }
        
        // 另一个手势命中横向列表，同样判定为冲突场景
        if let otherGestureView = otherGestureRecognizer.view,
           horizontalScrollViewIdentifierSet.contains(ObjectIdentifier(otherGestureView)) {
            return true
        }
        
        return false
    }
}
