//
//  ZHHPageListContainerView.swift
//  ZHHPageScrollView
//
//  Created by 桃色三岁 on 04/04/2026.
//  Copyright (c) 2026 桃色三岁. All rights reserved.
//

import UIKit

/**
 列表容器的类型
 - ScrollView：UIScrollView。优势：没有副作用。劣势：实时的视图内存占用相对大一点，因为加载之后的所有列表视图都在视图层级里面
 - CollectionView：UICollectionView。优势：因为列表被添加到cell上，实时的视图内存占用更少。劣势：因为cell的重用机制的问题，导致列表被移除屏幕外之后，会被放入缓存区，而不存在于视图层级中，如果刚好你的列表使用了下拉刷新视图，在快速切换过程中，就会导致下拉刷新回调不成功的问题。
 */
public enum ZHHPageListContainerType {
    case scrollView
    case collectionView
}

@objc public protocol ZHHPageListContainerScrollViewGestureDelegate: NSObjectProtocol {
    
    /// 手势开始前回调，返回是否允许识别
    @objc optional func pageListContainerScrollView(_ scrollView: UIScrollView, gestureRecognizerShouldBegin gestureRecognizer: UIGestureRecognizer) -> Bool
    
    /// 手势同时识别回调，返回是否允许同时识别
    @objc optional func pageListContainerScrollView(_ scrollView: UIScrollView, gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool
}

/// 判断当前横向手势是否应被拦截（用于嵌套滚动边界控制）
fileprivate func shouldBlockNestPanGesture(_ gestureRecognizer: UIGestureRecognizer, in scrollView: UIScrollView) -> Bool {
    guard let panGesture = gestureRecognizer as? UIPanGestureRecognizer else { return false }
    let velocityX = panGesture.velocity(in: panGesture.view ?? scrollView).x
    let maxOffsetX = max(scrollView.contentSize.width - scrollView.bounds.width, 0)

    if velocityX > 0 {
        // 右滑到最左边界后，交给外层处理
        return scrollView.contentOffset.x <= 0.5
    } else if velocityX < 0 {
        // 左滑到最右边界后，交给外层处理
        return scrollView.contentOffset.x >= maxOffsetX - 0.5
    }
    return false
}

/// 横向列表容器（CollectionView 方案）
/// 负责横向分页承载列表，并处理与外层容器的手势冲突
open class ZHHPageListContainerCollectionView: UICollectionView, UIGestureRecognizerDelegate {
    /// 是否开启嵌套手势边界控制
    open var isNestEnabled = false
    /// 手势决策代理，允许外部接管手势策略
    open weak var gestureDelegate: ZHHPageListContainerScrollViewGestureDelegate?
    
    /// 手势开始前判断：优先走外部代理，其次嵌套边界 / 侧滑返回（对齐 GK，不做 velocity 方向锁）
    public override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if let result = gestureDelegate?.pageListContainerScrollView?(self, gestureRecognizerShouldBegin: gestureRecognizer) {
            return result
        }
        if isNestEnabled, shouldBlockNestPanGesture(gestureRecognizer, in: self) {
            return false
        }
        if panBack(gestureRecognizer: gestureRecognizer) {
            return false
        }
        return true
    }
    
    /// 是否允许同时识别：命中返回手势时允许，与系统侧滑返回兼容
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if let result = gestureDelegate?.pageListContainerScrollView?(self, gestureRecognizer: gestureRecognizer, shouldRecognizeSimultaneouslyWith: otherGestureRecognizer) {
            return result
        }
        
        if panBack(gestureRecognizer: gestureRecognizer) {
            return true
        }
        
        return false
    }
    
    /// 识别是否触发系统侧滑返回手势
    func panBack(gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer == panGestureRecognizer {
            let point = panGestureRecognizer.translation(in: self)
            let state = gestureRecognizer.state
            
            let locationDistance = UIScreen.main.bounds.width
            
            if state == .began || state == .possible {
                let location = gestureRecognizer.location(in: self)
                if point.x > 0 && location.x < locationDistance && contentOffset.x <= 0 {
                    return true
                }
            }
        }
        return false
    }
}

@objc public protocol ZHHPageListContainerViewDelegate: NSObjectProtocol {
    /// 返回列表总数量
    func numberOfLists(in listContainerView: ZHHPageListContainerView) -> Int
    
    /// 按索引初始化并返回列表对象
    func listContainerView(_ listContainerView: ZHHPageListContainerView, initListAt index: Int) -> ZHHPageListViewDelegate
    
    /// 返回自定义 UIScrollView 或 UICollectionView 的 class
    @objc optional func scrollViewClass(in listContainerView: ZHHPageListContainerView) -> AnyClass?
    
    /// 控制能否初始化对应 index 的列表
    @objc optional func listContainerView(_ listContainerView: ZHHPageListContainerView, canInitListAt index: Int) -> Bool
    
    /// 列表显示完成回调
    @objc optional func listContainerView(_ containerView: ZHHPageListContainerView, listDidAppearAt index: Int)
}

open class ZHHPageListContainerView: UIView {
    /// 当前容器类型（scrollView / collectionView）
    public private(set) var type: ZHHPageListContainerType
    /// 列表容器代理，负责提供列表数量与列表实例
    public private(set) weak var delegate: ZHHPageListContainerViewDelegate?
    /// 对外统一暴露的横向滚动视图
    public private(set) var scrollView: UIScrollView!
    public var isNestEnabled = false {
        didSet {
            updateScrollViewNestEnabled()
        }
    }
    public weak var gestureDelegate: ZHHPageListContainerScrollViewGestureDelegate? {
        didSet {
            updateScrollViewGestureDelegate()
        }
    }
    /// 横向分页拖动开始/结束（`true` 开始，`false` 结束），供外层暂停/恢复主表滚动
    public var horizontalScrollStateChanged: ((Bool) -> Void)?
    /// 是否已向外通知「横向滚动中」，用于 cancelled / 异常结束时避免漏发 ended
    private var isHorizontalScrollActive = false
    /// 已经加载过的列表字典。key是index，value是对应的列表
    open var validListDict = [Int: ZHHPageListViewDelegate]()
    /// 滚动切换的时候，滚动距离超过一页的多少百分比，就触发列表的初始化。默认0.01（即列表显示了一点就触发加载）。范围0~1，开区间不包括0和1
    open var initListPercent: CGFloat = 0.01 {
        didSet {
            if initListPercent <= 0 || initListPercent >= 1 {
                assertionFailure("initListPercent值范围为开区间(0,1)，即不包括0和1")
                initListPercent = min(max(initListPercent, 0.01), 0.99)
            }
        }
    }
    /// 默认选中的索引
    public var defaultSelectedIndex: Int = 0 {
        didSet {
            currentIndex = defaultSelectedIndex
        }
    }
    /// 当前已显示的索引
    public private(set) var currentIndex: Int = 0
    /// collectionView 方案下的内部容器
    private var collectionView: UICollectionView!
    /// 用于手动转发生命周期的容器控制器
    private var containerVC: ZHHPageListContainerViewController!
    /// 滚动过程中将要出现的索引
    private var willAppearIndex: Int = -1
    /// 滚动过程中将要消失的索引
    private var willDisappearIndex: Int = -1
    
    /// 使用代理与容器类型初始化列表容器视图
    public init(delegate: ZHHPageListContainerViewDelegate, type: ZHHPageListContainerType = .collectionView) {
        self.delegate = delegate
        self.type = type
        super.init(frame: .zero)
        initSubviews()
    }
    
    @available(*, unavailable)
    /// 不支持通过 xib/storyboard 初始化
    required public init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// 初始化内部容器与滚动视图（按 type 选择 ScrollView / CollectionView）
    private func initSubviews() {
        guard let delegate = delegate else { return }
        containerVC = ZHHPageListContainerViewController()
        containerVC.view.backgroundColor = UIColor.clear
        addSubview(containerVC.view)
        containerVC.viewWillAppearClosure = { [weak self] in
            guard let self = self else { return }
            self.listWillAppear(at: self.currentIndex)
        }
        containerVC.viewDidAppearClosure = { [weak self] in
            guard let self = self else { return }
            self.listDidAppear(at: self.currentIndex)
        }
        containerVC.viewWillDisappearClosure = { [weak self] in
            guard let self = self else { return }
            self.listWillDisappear(at: self.currentIndex)
        }
        containerVC.viewDidDisappearClosure = { [weak self] in
            guard let self = self else { return }
            self.listDidDisappear(at: self.currentIndex)
        }
        
        switch type {
        case .scrollView:
            if let scrollViewClass = delegate.scrollViewClass?(in: self) as? UIScrollView.Type {
                scrollView = scrollViewClass.init()
            } else {
                scrollView = ZHHPageListContainerScrollView()
            }
            scrollView.backgroundColor = .clear
            scrollView.delegate = self
            scrollView.isPagingEnabled = true
            scrollView.showsVerticalScrollIndicator = false
            scrollView.showsHorizontalScrollIndicator = false
            scrollView.scrollsToTop = false
            scrollView.bounces = false
            scrollView.contentInsetAdjustmentBehavior = .never
            containerVC.view.addSubview(scrollView)
        case .collectionView:
            let layout = UICollectionViewFlowLayout()
            layout.minimumLineSpacing = 0
            layout.minimumInteritemSpacing = 0
            layout.scrollDirection = .horizontal
            
            if let collectionViewClass = delegate.scrollViewClass?(in: self) as? UICollectionView.Type {
                collectionView = collectionViewClass.init(frame: .zero, collectionViewLayout: layout)
            } else {
                collectionView = ZHHPageListContainerCollectionView(frame: .zero, collectionViewLayout: layout)
            }
            collectionView.backgroundColor = .clear
            collectionView.isPagingEnabled = true
            collectionView.showsVerticalScrollIndicator = false
            collectionView.showsHorizontalScrollIndicator = false
            collectionView.scrollsToTop = false
            collectionView.bounces = false
            collectionView.dataSource = self
            collectionView.delegate = self
            collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
            collectionView.isPrefetchingEnabled = false
            collectionView.contentInsetAdjustmentBehavior = .never
            containerVC.view.addSubview(collectionView)
            // 让外部统一访问scrollView
            scrollView = collectionView
        }
    }
    
    /// 即将加入父视图时，向上查找并挂载内部容器控制器
    open override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        if containerVC.parent != nil { return }
        var next: UIResponder? = newSuperview
        while next != nil {
            if let vc = next as? UIViewController {
                vc.addChild(containerVC)
                break
            }
            next = next?.next
        }
    }
    
    /// 布局容器与列表视图，并同步 contentSize/contentOffset
    open override func layoutSubviews() {
        super.layoutSubviews()
        
        guard let delegate = delegate else { return }
        containerVC.view.frame = bounds
        switch type {
        case .scrollView:
            if scrollView.frame == .zero || scrollView.bounds.size != bounds.size {
                scrollView.frame = bounds
                scrollView.contentSize = CGSize(width: scrollView.bounds.size.width * CGFloat(delegate.numberOfLists(in: self)), height: scrollView.bounds.size.height)
                validListDict.forEach {
                    $0.value.listView?().frame = CGRect(x: CGFloat($0.key) * scrollView.bounds.size.width, y: 0, width: scrollView.bounds.size.width, height: scrollView.bounds.size.height)
                }
                scrollView.contentOffset = CGPoint(x: CGFloat(currentIndex) * scrollView.bounds.size.width, y: 0)
            }else {
                scrollView.frame = bounds
                scrollView.contentSize = CGSize(width: scrollView.bounds.size.width * CGFloat(delegate.numberOfLists(in: self)), height: scrollView.bounds.size.height)
            }
        case .collectionView:
            if collectionView.frame == .zero || collectionView.bounds.size != bounds.size {
                collectionView.frame = bounds
                collectionView.collectionViewLayout.invalidateLayout()
                collectionView.reloadData()
                collectionView.contentOffset = CGPoint(x: CGFloat(currentIndex) * collectionView.bounds.size.width, y: 0)
            }else {
                collectionView.frame = bounds
            }
        }
    }
    
    /// 外部切换到指定列表
    public func selectItem(at index: Int, animated: Bool) {
        if !checkIndexValid(index) { return }
        if currentIndex == index { return }
        let offset = CGPointMake(CGFloat(index) * scrollView.bounds.width, 0)
        scrollView.setContentOffset(offset, animated: animated)
        didClickSelectedItem(at: index)
    }
    
    // MARK: - ListContainer
    /// 返回内容容器对应的横向滚动视图
    public func contentScrollView() -> UIScrollView {
        return scrollView
    }
    
    /// 占位方法：用于兼容外部容器协议滚动联动回调
    public func scrolling(from leftIndex: Int, to rightIndex: Int, percent: CGFloat, selectedIndex: Int) {
    }
    
    /// 点击分段项后触发列表生命周期切换
    public func didClickSelectedItem(at index: Int) {
        if !checkIndexValid(index) { return }
        willAppearIndex = -1
        willDisappearIndex = -1
        if currentIndex != index {
            listWillDisappear(at: currentIndex)
            listDidDisappear(at: currentIndex)
            listWillAppear(at: index)
            listDidAppear(at: index)
        }
    }
    
    /// 重新加载所有列表数据并恢复当前选中列表生命周期
    public func reloadData() {
        guard let delegate = delegate else { return }
        if currentIndex < 0 || currentIndex >= delegate.numberOfLists(in: self) {
            defaultSelectedIndex = 0
            currentIndex = 0
        }
        validListDict.values.forEach {
            if let listVC = $0 as? UIViewController {
                listVC.removeFromParent()
            }
            $0.listView?().removeFromSuperview()
        }
        validListDict.removeAll()
        if type == .scrollView {
            scrollView.contentSize = CGSize(width: scrollView.bounds.size.width * CGFloat(delegate.numberOfLists(in: self)), height: scrollView.bounds.size.height)
        }else {
            collectionView.reloadData()
        }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.listWillAppear(at: self.currentIndex)
            self.listDidAppear(at: self.currentIndex)
        }
    }
    
    // MARK: - Private
    /// 按需初始化列表（懒加载核心入口）
    func initListIfNeeded(at index: Int) {
        guard let delegate = delegate else { return }
        if delegate.listContainerView?(self, canInitListAt: index) == false {
            return
        }
        if validListDict[index] != nil { return }
        let list = delegate.listContainerView(self, initListAt: index)
        if let vc = list as? UIViewController {
            containerVC.addChild(vc)
        }
        validListDict[index] = list
        guard let listView = list.listView?() else { return }
        switch type {
        case .scrollView:
            listView.frame = CGRect(x: CGFloat(index) * scrollView.bounds.size.width, y: 0, width: scrollView.bounds.size.width, height: scrollView.bounds.size.height)
            scrollView.addSubview(listView)
        case .collectionView:
            if let cell = collectionView.cellForItem(at: IndexPath(item: index, section: 0)) {
                cell.contentView.subviews.forEach { $0.removeFromSuperview() }
                listView.frame = cell.contentView.bounds
                cell.contentView.addSubview(listView)
            }
        }
    }
    
    /// 列表即将显示：初始化未创建列表并转发生命周期
    private func listWillAppear(at index: Int) {
        guard checkIndexValid(index) else { return }
        if validListDict[index] == nil {
            initListIfNeeded(at: index)
        }
        guard let list = validListDict[index] else { return }
        list.listWillAppear?()
        if let vc = list as? UIViewController {
            vc.beginAppearanceTransition(true, animated: false)
        }
    }
    
    /// 列表已显示：更新 currentIndex 并结束控制器过渡
    private func listDidAppear(at index: Int) {
        guard checkIndexValid(index) else { return }
        currentIndex = index
        let list = validListDict[index]
        list?.listDidAppear?()
        if let vc = list as? UIViewController {
            vc.endAppearanceTransition()
        }
        delegate?.listContainerView?(self, listDidAppearAt: index)
    }
    
    /// 列表即将消失：转发列表与控制器生命周期
    private func listWillDisappear(at index: Int) {
        guard checkIndexValid(index) else { return }
        let list = validListDict[index]
        list?.listWillDisappear?()
        if let vc = list as? UIViewController {
            vc.beginAppearanceTransition(false, animated: false)
        }
    }
    
    /// 列表已消失：结束控制器过渡
    private func listDidDisappear(at index: Int) {
        guard checkIndexValid(index) else { return }
        let list = validListDict[index]
        list?.listDidDisappear?()
        if let vc = list as? UIViewController {
            vc.endAppearanceTransition()
        }
    }
    
}

// MARK: - Private Helpers

private extension ZHHPageListContainerView {
    /// 校验列表索引合法性，避免越界调用生命周期
    func checkIndexValid(_ index: Int) -> Bool {
        guard let delegate = delegate else { return false }
        let count = delegate.numberOfLists(in: self)
        if count <= 0 || index < 0 || index >= count {
            return false
        }
        return true
    }
    
    /// 根据滚动百分比完成“将出现/将消失”列表的最终状态切换
    func listDidAppearOrDisappear(scrollView: UIScrollView) {
        let pageWidth = scrollView.bounds.size.width
        guard pageWidth > 0 else { return }
        let currentIndexPercent = scrollView.contentOffset.x / pageWidth
        let compareTolerance: CGFloat = 0.5 / pageWidth
        if willAppearIndex != -1 && willDisappearIndex != -1 {
            let appearIndex = willAppearIndex
            let disappearIndex = willDisappearIndex
            if willAppearIndex > willDisappearIndex {
                // 将要出现的列表在右边
                if currentIndexPercent >= CGFloat(willAppearIndex) - compareTolerance {
                    willDisappearIndex = -1
                    willAppearIndex = -1
                    listDidDisappear(at: disappearIndex)
                    listDidAppear(at: appearIndex)
                }
            }else {
                // 将要出现的列表在左边
                if currentIndexPercent <= CGFloat(willAppearIndex) + compareTolerance {
                    willDisappearIndex = -1
                    willAppearIndex = -1
                    listDidDisappear(at: disappearIndex)
                    listDidAppear(at: appearIndex)
                }
            }
        }
    }

    /// 滑动中途取消时，恢复生命周期状态，避免出现错乱
    func restoreAppearanceTransitionIfNeeded() {
        // 滑动到一半又取消滑动时，恢复列表生命周期状态
        if willDisappearIndex == -1 { return }
        listWillAppear(at: willDisappearIndex)
        listWillDisappear(at: willAppearIndex)
        listDidAppear(at: willDisappearIndex)
        listDidDisappear(at: willAppearIndex)
        willDisappearIndex = -1
        willAppearIndex = -1
    }
}

extension ZHHPageListContainerView: UICollectionViewDataSource, UICollectionViewDelegate {
    /// 返回容器内列表项数量
    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        guard let delegate = delegate else { return 0 }
        return delegate.numberOfLists(in: self)
    }
    
    /// 返回指定索引的容器 cell，并挂载已初始化的列表视图
    public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        let list = validListDict[indexPath.item]
        if let listView = list?.listView?() {
            listView.frame = cell.bounds
            cell.contentView.addSubview(listView)
        }
        return cell
    }
    
    /// 横向滚动联动：控制列表初始化时机与生命周期过渡
    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard let delegate = delegate else { return }
        guard scrollView.isDragging || scrollView.isTracking || scrollView.isDecelerating else { return }
        let pageWidth = scrollView.bounds.size.width
        guard pageWidth > 0 else { return }
        let percent = scrollView.contentOffset.x / pageWidth
        let maxCount = delegate.numberOfLists(in: self)
        guard maxCount > 0 else { return }
        var leftIndex = Int(floor(Double(percent)))
        leftIndex = max(0, min(maxCount - 1, leftIndex))
        let rightIndex = leftIndex + 1
        if (percent < 0 || rightIndex >= maxCount) {
            listDidAppearOrDisappear(scrollView: scrollView)
            return
        }
        // remainderRatio 表示当前页内滚动进度（0~1）
        let remainderRatio = percent - CGFloat(leftIndex)
        if rightIndex == currentIndex {
            // 当前选中的在右边，用户正在从右往左滑动
            if validListDict[leftIndex] == nil && remainderRatio < (1 - initListPercent) {
                initListIfNeeded(at: leftIndex)
            }else if validListDict[leftIndex] != nil {
                if willAppearIndex == -1 {
                    willAppearIndex = leftIndex
                    listWillAppear(at: willAppearIndex)
                }
            }
            if willDisappearIndex == -1 {
                willDisappearIndex = rightIndex
                listWillDisappear(at: willDisappearIndex)
            }
        }else {
            // 当前选中的在左边，用户正在从左往右滑动
            if validListDict[rightIndex] == nil && remainderRatio > initListPercent {
                initListIfNeeded(at: rightIndex)
            }else if validListDict[rightIndex] != nil {
                if willAppearIndex == -1 {
                    willAppearIndex = rightIndex
                    listWillAppear(at: willAppearIndex)
                }
            }
            if willDisappearIndex == -1 {
                willDisappearIndex = leftIndex
                listWillDisappear(at: leftIndex)
            }
        }
        listDidAppearOrDisappear(scrollView: scrollView)
    }
    
    /// 开始拖拽时处理滑动中断状态恢复，并通知外层暂停主表滚动
    public func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        notifyHorizontalScrollStateChanged(true)
        restoreAppearanceTransitionIfNeeded()
    }
    
    /// 结束拖拽且不减速时处理滑动中断状态恢复，并通知外层恢复主表滚动
    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            restoreAppearanceTransitionIfNeeded()
            notifyHorizontalScrollStateChanged(false)
        }
    }

    /// 减速结束时恢复主表滚动能力
    public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        restoreAppearanceTransitionIfNeeded()
        notifyHorizontalScrollStateChanged(false)
    }

    /// 动画滚动结束时同样补发 ended，避免 isScrollEnabled 卡在 false
    public func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        notifyHorizontalScrollStateChanged(false)
    }
}

extension ZHHPageListContainerView: UICollectionViewDelegateFlowLayout {
    /// 返回每个分页 cell 的尺寸（与容器同宽高）
    public func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return bounds.size
    }
}

// MARK: - ScrollView State Sync

private extension ZHHPageListContainerView {
    /// 同步 isNestEnabled 到具体滚动容器实现
    func updateScrollViewNestEnabled() {
        if let scrollView = scrollView as? ZHHPageListContainerScrollView {
            scrollView.isNestEnabled = isNestEnabled
        } else if let scrollView = scrollView as? ZHHPageListContainerCollectionView {
            scrollView.isNestEnabled = isNestEnabled
        }
    }

    /// 同步 gestureDelegate 到具体滚动容器实现
    func updateScrollViewGestureDelegate() {
        if let scrollView = scrollView as? ZHHPageListContainerScrollView {
            scrollView.gestureDelegate = gestureDelegate
        } else if let scrollView = scrollView as? ZHHPageListContainerCollectionView {
            scrollView.gestureDelegate = gestureDelegate
        }
    }

    /// 去重通知横向滚动开始/结束，防止漏发 ended 导致主表 isScrollEnabled 卡死
    func notifyHorizontalScrollStateChanged(_ isScrolling: Bool) {
        if isScrolling {
            guard !isHorizontalScrollActive else { return }
            isHorizontalScrollActive = true
            horizontalScrollStateChanged?(true)
        } else {
            guard isHorizontalScrollActive else { return }
            isHorizontalScrollActive = false
            horizontalScrollStateChanged?(false)
        }
    }
}

open class ZHHPageListContainerScrollView: UIScrollView, UIGestureRecognizerDelegate {
    /// 是否开启嵌套手势边界控制
    open var isNestEnabled = false
    /// 手势决策代理，允许外部接管手势策略
    open weak var gestureDelegate: ZHHPageListContainerScrollViewGestureDelegate?
    
    /// 手势开始前判断：优先走外部代理，其次嵌套边界 / 侧滑返回（对齐 GK，不做 velocity 方向锁）
    public override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if let result = gestureDelegate?.pageListContainerScrollView?(self, gestureRecognizerShouldBegin: gestureRecognizer) {
            return result
        }
        if isNestEnabled, shouldBlockNestPanGesture(gestureRecognizer, in: self) {
            return false
        }
        if panBack(gestureRecognizer: gestureRecognizer) {
            return false
        }
        return true
    }
    
    /// 是否允许同时识别：命中返回手势时允许，与系统侧滑返回兼容
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if let result = gestureDelegate?.pageListContainerScrollView?(self, gestureRecognizer: gestureRecognizer, shouldRecognizeSimultaneouslyWith: otherGestureRecognizer) {
            return result
        }
        
        if panBack(gestureRecognizer: gestureRecognizer) {
            return true
        }
        
        return false
    }
    
    /// 识别是否触发系统侧滑返回手势
    fileprivate func panBack(gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer == panGestureRecognizer {
            let point = panGestureRecognizer.translation(in: self)
            let state = gestureRecognizer.state
            
            let locationDistance = UIScreen.main.bounds.size.width
            
            if state == .began || state == .possible {
                let location = gestureRecognizer.location(in: self)
                if point.x > 0 && location.x < locationDistance && contentOffset.x <= 0 {
                    return true
                }
            }
        }
        return false
    }
}

class ZHHPageListContainerViewController: UIViewController {
    /// 手动转发：即将显示
    var viewWillAppearClosure: (() -> ())?
    /// 手动转发：已显示
    var viewDidAppearClosure: (() -> ())?
    /// 手动转发：即将消失
    var viewWillDisappearClosure: (() -> ())?
    /// 手动转发：已消失
    var viewDidDisappearClosure: (() -> ())?
    override var shouldAutomaticallyForwardAppearanceMethods: Bool { return false }
    
    /// 手动转发生命周期：即将显示
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewWillAppearClosure?()
    }
    
    /// 手动转发生命周期：已显示
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        viewDidAppearClosure?()
    }
    
    /// 手动转发生命周期：即将消失
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        viewWillDisappearClosure?()
    }
    
    /// 手动转发生命周期：已消失
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        viewDidDisappearClosure?()
    }
}
