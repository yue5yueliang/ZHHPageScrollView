//
//  ZHHPageScrollView.swift
//  ZHHPageScrollView
//
//  Created by 桃色三岁 on 04/04/2026.
//  Copyright (c) 2026 桃色三岁. All rights reserved.
//

import UIKit

@objc public protocol ZHHPageListViewDelegate : NSObjectProtocol {
    // MARK: - 必须实现
    
    /// 返回列表内部持有的滚动视图（如 `UIScrollView` / `UITableView` / `UICollectionView`）
    ///
    /// - Returns: 列表滚动视图
    func listScrollView() -> UIScrollView
    
    
    /// 绑定列表滚动回调
    /// 在子列表的 `scrollViewDidScroll` 中需要调用 `callback`，用于通知外层联动滚动
    ///
    /// - Parameter callBack: 子列表滚动时需要触发的回调
    func listViewDidScroll(callBack: @escaping (UIScrollView)->())
    
    // MARK: - 可选实现
    
    /// 返回列表根视图（可选实现）
    ///
    /// - Returns: 列表根视图
    @objc optional func listView() -> UIView
    
    /// 列表即将显示回调（懒加载容器模式有效）
    @objc optional func listWillAppear()
    /// 列表已显示回调（懒加载容器模式有效）
    @objc optional func listDidAppear()
    /// 列表即将消失回调（懒加载容器模式有效）
    @objc optional func listWillDisappear()
    /// 列表已消失回调（懒加载容器模式有效）
    @objc optional func listDidDisappear()
    
    /// 是否需要由当前子列表接管滚动
    /// - Returns: `true` 表示当前列表需要接管滚动控制权
    @objc optional func isListScrollViewNeedScroll() -> Bool
}

@objc public protocol ZHHPageScrollViewDelegate : NSObjectProtocol {
    // MARK: - 必须实现
    
    /// 返回主表头视图
    ///
    /// - Parameter pageScrollView: 当前分页滚动容器实例
    /// - Returns: 主表头视图
    func headerView(in pageScrollView: ZHHPageScrollView) -> UIView
    
    // MARK: - 可选实现（懒加载策略）
    // 优先级高于属性 isLazyLoadList
    
    /// 返回是否懒加载列表（据此代理实现懒加载和非懒加载相应方法）
    ///
    /// - Parameter pageScrollView: 当前分页滚动容器实例
    /// - Returns: 是否懒加载
    @objc optional func shouldLazyLoadList(in pageScrollView: ZHHPageScrollView) -> Bool
    
    // MARK: - 非懒加载模式下必须实现
    // 当 `shouldLazyLoadList(in:)` 返回 `false`（或未实现且 isLazyLoadList = false）时，需实现以下方法
    
    /// 返回分页视图（承载分段栏和列表容器）
    ///
    /// - Parameter pageScrollView: 当前分页滚动容器实例
    /// - Returns: 分页视图
    @objc optional func pageView(in pageScrollView: ZHHPageScrollView) -> UIView
    
    /// 返回所有列表对象（每个列表需实现 `ZHHPageListViewDelegate`）
    ///
    /// - Parameter pageScrollView: 当前分页滚动容器实例
    /// - Returns: 列表对象数组
    @objc optional func listView(in pageScrollView: ZHHPageScrollView) -> [ZHHPageListViewDelegate]
    
    // MARK: - 懒加载模式下必须实现
    // 当 `shouldLazyLoadList(in:)` 返回 `true`（或未实现且 isLazyLoadList = true）时，需实现以下方法
    
    /// 返回中间分段视图
    ///
    /// - Parameter pageScrollView: 当前分页滚动容器实例
    /// - Returns: 分段视图
    @objc optional func segmentedView(in pageScrollView: ZHHPageScrollView) -> UIView
    
    /// 返回列表的数量
    ///
    /// - Parameter pageScrollView: 当前分页滚动容器实例
    /// - Returns: 列表的数量
    @objc optional func numberOfLists(in pageScrollView: ZHHPageScrollView) -> Int
    
    /// 根据index初始化一个列表实例，需实现`ZHHPageListViewDelegate`代理
    ///
    /// - Parameters:
    ///   - pageScrollView: 当前分页滚动容器实例
    ///   - index: 对应的索引
    /// - Returns: 实例对象
    @objc optional func pageScrollView(_ pageScrollView: ZHHPageScrollView, initListAtIndex index: Int) -> ZHHPageListViewDelegate
    
    // MARK: - 可选实现（滚动与刷新扩展回调）
    
    /// mainTableView 开始拖拽回调
    ///
    /// - Parameter scrollView: mainTableView
    @objc optional func mainTableViewWillBeginDragging(_ scrollView: UIScrollView)
    
    /// mainTableView 滚动回调，可用于实现导航栏渐变、头图缩放等功能
    ///
    /// - Parameters:
    ///   - scrollView: mainTableView
    ///   - isMainCanScroll: mainTableView是否可滑动，YES表示可滑动，没有到达临界点，NO表示不可滑动，已到达临界点
    @objc optional func mainTableViewDidScroll(_ scrollView: UIScrollView, isMainCanScroll: Bool)
    
    /// mainTableView 结束拖拽回调
    ///
    /// - Parameters:
    ///   - scrollView: mainTableView
    ///   - willDecelerate: 是否将要减速
    @objc optional func mainTableViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate: Bool)
    
    /// mainTableView 减速结束回调
    ///
    /// - Parameter scrollView: mainTableView
    @objc optional func mainTableViewDidEndDecelerating(_ scrollView: UIScrollView)
    
    /// mainTableView 滚动动画结束回调
    /// - Parameter scrollView: mainTableView
    @objc optional func mainTableViewDidEndScrollingAnimation(_ scrollView: UIScrollView)
    
    /// pageScrollView 刷新 cell 回调
    /// - Parameter pageScrollView: 当前分页滚动容器实例
    @objc optional func pageScrollViewReloadCell(_ pageScrollView: ZHHPageScrollView)
    
    /// 更新 pageScrollView 的 cell 属性
    /// 可用于更新 cell 背景色等显示属性
    @objc optional func pageScrollViewUpdateCell(_ pageScrollView: ZHHPageScrollView, cell: UITableViewCell)
    
    /// 返回自定义 `UIScrollView` 或 `UICollectionView` 的类型
    /// 用于替换列表容器内部使用的滚动视图
    @objc optional func scrollViewClassInListContainerView(in pageScrollView: ZHHPageScrollView) -> AnyClass?
    
    /// 控制指定 index 的列表是否允许初始化
    /// 可用于按业务状态延迟或阻止某些列表创建
    @objc optional func pageScrollViewListCanInit(_ pageScrollView: ZHHPageScrollView, containerView: ZHHPageListContainerView, at index: Int) -> Bool
    
    /// 列表显示完成回调
    /// - Parameters:
    ///   - pageScrollView: 当前分页滚动容器实例
    ///   - index: 当前显示的列表索引
    @objc optional func pageScrollViewListDidAppear(_ pageScrollView: ZHHPageScrollView, at index: Int)
}

open class ZHHPageScrollView: UIView {
    // 外部代理，提供头部、列表与滚动回调
    open weak var delegate: ZHHPageScrollViewDelegate!
    // 主列表
    open var mainTableView: ZHHPageTableView!
    // 包裹segmentedView和列表容器的view
    open var pageView: UIView?
    // 当前滑动的子列表
    open var currentListScrollView = UIScrollView()
    // 容器样式
    open var listContainerType: ZHHPageListContainerType = .collectionView
    // 懒加载时使用的容器
    open lazy var listContainerView: ZHHPageListContainerView = {
        let containerView = ZHHPageListContainerView(delegate: self, type: listContainerType)
        // 横向分页拖动时自动暂停主表，避免斜滑带动整页上下滚
        containerView.horizontalScrollStateChanged = { [weak self] isScrolling in
            guard let self else { return }
            if isScrolling {
                self.horizonScrollViewWillBeginScroll()
            } else {
                self.horizonScrollViewDidEndedScroll()
            }
        }
        return containerView
    }()
    
    // 横向滑动的scrollView列表，用于解决左右滑动与上下滑动手势冲突
    open var horizontalScrollViewList: [UIScrollView]? {
        didSet {
            syncHorizontalScrollList()
        }
    }
    
    // 当前已经加载过可用的列表字典，key是index值，value是对应的列表
    public var validListDict = [Int: ZHHPageListViewDelegate]()
    
    // 吸顶临界点高度（默认：状态栏+导航栏）
    public var ceilPointHeight: CGFloat = ZHHPageLayoutMetrics.navigationBarHeight
    
    // 是否允许列表下拉刷新，默认为NO
    public var isAllowListRefresh: Bool = false
    
    // 是否禁止mainScrollView在到达临界点后继续滑动，默认为NO
    public var isDisableMainScrollInCeil: Bool = false
    
    // 列表容器在UITableViewFooter中显示（默认NO）
    public var isShowInFooter: Bool = false
    
    // 是否懒加载列表
    public var isLazyLoadList: Bool = false {
        didSet {
            applyListLoadingMode(reloadLazyContainer: false)
        }
    }
    
    // 是否禁止主页滑动，默认NO
    public var isMainScrollDisabled: Bool = false {
        didSet {
            mainTableView.isScrollEnabled = !isMainScrollDisabled
            if isMainScrollDisabled {
                mainTableView.scrollsToTop = false
            }
        }
    }
    
    // 是否内部控制指示器的显示与隐藏（默认为NO）
    public var isControlVerticalIndicator: Bool = false
    
    // 刷新headerView后是否恢复到原始状态
    public var isRestoreWhenRefreshHeader: Bool = false
    
    // 刷新headerView后是否保持临界状态
    public var isKeepCriticalWhenRefreshHeader: Bool = false
    
    // 自动查找横向scrollView，设置为YES则不用传入horizontalScrollViewList，默认false
    public var isAutoFindHorizontalScrollView: Bool = false
    
    // MARK: - 内部属性，尽量不要修改
    // 是否滑动到临界点，可以有偏差
    public var isCriticalPoint: Bool = false
    // 是否达到临界点，无偏差
    public var isCeilPoint: Bool = false
    // mainTableView是否可以滑动
    public var isMainCanScroll: Bool = true
    // listScrollView是否可以滑动
    public var isListCanScroll: Bool = false
    
    // 是否开始拖拽，只有在拖拽中才去处理滑动，解决使用mj_header可能出现的bug
    var isBeginDragging: Bool = false
    
    // 快速切换原点和临界点
    var isScrollToOriginal: Bool = false
    // 快速切换到临界点时的状态标记
    var isScrollToCritical: Bool = false
    
    // 是否加载
    var isLoaded: Bool = false
    
    // headerView的高度
    var headerHeight: CGFloat = 0
    // 刷新header后触发一次状态修正
    var isRefreshHeader = false
    
    // 临界点对应的纵向偏移
    var criticalPoint: CGFloat = 0
    // 临界点对应的contentOffset
    var criticalOffset: CGPoint = .zero
    
    // 自动查找到的横向scrollView集合
    var allScrollViews = [UIScrollView]()
    
    // 列表声明需要接管滚动时的状态标记
    var isListNeedScroll: Bool = false
    
    /// 通过代理初始化分页滚动容器
    public init(delegate: ZHHPageScrollViewDelegate) {
        self.delegate = delegate
        super.init(frame: .zero)
        initSubviews()
    }
    
    /// xib/storyboard 初始化入口，内部同样走统一子视图初始化
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        initSubviews()
    }
    
    /// 布局主表并在已加载状态下刷新主容器
    open override func layoutSubviews() {
        super.layoutSubviews()
        
        if mainTableView.frame.equalTo(bounds) { return }
        mainTableView.frame = bounds
        if !isLoaded { return }
        reloadMainContainer()
    }
    
    /// 初始化主表与基础配置
    fileprivate func initSubviews() {
        mainTableView = ZHHPageTableView(frame: .zero, style: .plain)
        mainTableView.dataSource = self
        mainTableView.delegate = self
        mainTableView.separatorStyle = .none
        mainTableView.showsVerticalScrollIndicator = false
        mainTableView.showsHorizontalScrollIndicator = false
        mainTableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        mainTableView.contentInsetAdjustmentBehavior = .never
        mainTableView.setValue(0, forKey: "sectionHeaderTopPadding")
        addSubview(mainTableView)
        refreshHeaderView()
        
        syncHorizontalScrollList()
    }
    
    // MARK: - Public Methods
    /// 刷新头部视图并重算吸顶临界点
    public func refreshHeaderView() {
        let headerView = delegate.headerView(in: self)
        mainTableView.tableHeaderView = headerView
        headerHeight = headerView.frame.height
        
        criticalPoint = abs(mainTableView.rect(forSection: 0).origin.y - ceilPointHeight)
        criticalOffset = CGPoint(x: 0, y: criticalPoint)
        
        if isRestoreWhenRefreshHeader {
            scrollToOriginalPoint(false)
        }else {
            if isKeepCriticalWhenRefreshHeader && isCeilPoint {
                isRefreshHeader = true
                scrollToCriticalPoint(false)
            }
        }
    }
    
    /// 刷新分段视图高度变化后的列表容器位置
    public func refreshSegmentedView() {
        guard shouldLazyLoadListView() else { return }
        let segmentedView = delegate.segmentedView?(in: self)
        listContainerView.frame.origin.y = segmentedView?.frame.height ?? 0
    }
    
    /// 重新加载列表数据并重置滚动状态依赖数据
    public func reloadData() {
        isLoaded = true
        let lazyLoadEnabled = shouldLazyLoadListView()
        
        validListDict.values.forEach {
            if lazyLoadEnabled {
                $0.listView?().removeFromSuperview()
            }
        }
        validListDict.removeAll()
        
        // 设置列表加载方式
        applyListLoadingMode(reloadLazyContainer: true, lazyLoadEnabled: lazyLoadEnabled)
        reloadMainContainer()
        
        criticalPoint = abs(mainTableView.rect(forSection: 0).origin.y - ceilPointHeight)
        criticalOffset = CGPoint(x: 0, y: criticalPoint)
        
        if (!isAutoFindHorizontalScrollView) { return }
        // 延迟查找横向滚动视图，确保列表视图层级已完成挂载
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self else { return }
            self.findHorizontalScrollViews()
        }
    }
    
    /// 横向滚动开始时临时关闭主表滚动，规避手势冲突
    public func horizonScrollViewWillBeginScroll() {
        mainTableView.isScrollEnabled = false
    }
    
    /// 横向滚动结束时恢复主表滚动能力（尊重 isMainScrollDisabled）
    public func horizonScrollViewDidEndedScroll() {
        mainTableView.isScrollEnabled = !isMainScrollDisabled
    }
    
    public func scrollToOriginalPoint(_ animated: Bool? = true) {
        // 回到原点时将滚动控制权交回主表，并重置吸顶状态
        // 这里做了0.01秒的延时，是为了解决一个坑：
        // 当通过手势滑动结束调用此方法时，会有可能出现动画结束后UITableView没有回到原点的bug
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) { [weak self] in
            guard let self else { return }
            if self.mainTableView.contentOffset == .zero { return }
            if self.isScrollToOriginal { return }
            
            if animated == true {
                self.isScrollToOriginal = true
            }
            
            if self.isScrollToCritical {
                self.isScrollToCritical = false
            }
            
            self.isCeilPoint     = false
            self.isCriticalPoint = false
            self.isMainCanScroll = true
            self.isListCanScroll = false
            
            self.mainTableView.setContentOffset(.zero, animated: animated ?? true)
        }
    }
    
    public func scrollToCriticalPoint(_ animated: Bool? = true) {
        // 将主表固定到临界点，把滚动控制权切换给当前子列表
        if (mainTableView.contentOffset == criticalOffset) { return }
        if isScrollToCritical { return }
        
        if animated == true {
            isScrollToCritical = true
        }else {
            isCeilPoint = true
            isCriticalPoint = true
        }
        
        if isScrollToOriginal {
            isScrollToOriginal = false
        }
        
        mainTableView.setContentOffset(criticalOffset, animated: animated ?? true)
        
        isMainCanScroll = false
        isListCanScroll = true
        
        mainTableViewCanScrollUpdate()
    }
    
    /// 选中并切换到指定索引列表（仅懒加载容器模式有效）
    public func selectList(with index: Int, animated: Bool) {
        if shouldLazyLoadListView() {
            listContainerView.selectItem(at: index, animated: animated)
        }
    }
    
    /// 处理子列表滚动，决定主表与子列表的滚动权限切换
    public func listScrollViewDidScroll(scrollView: UIScrollView) {
        // 子列表滚动时，根据偏移量动态切换主表与子列表的可滚动状态
        if scrollView.window == nil { return }
        currentListScrollView = scrollView
        
        if isListScrollViewNeedScroll() { return }
        if isMainScrollDisabled { return }
        if isScrollToOriginal || isScrollToCritical { return }
        
        // 获取listScrollView偏移量
        let offsetY = scrollView.contentOffset.y
        
        // listScrollView下滑至offsetY小于0，禁止其滑动，让mainTableView可下滑
        if offsetY <= 0 {
            if isDisableMainScrollInCeil {
                if isAllowListRefresh && offsetY <= 0 && isCeilPoint {
                    updateScrollPermission(mainCanScroll: false, listCanScroll: true)
                } else {
                    switchToMainScroll(scrollView)
                }
            } else {
                if isAllowListRefresh && offsetY < 0 && mainTableView.contentOffset.y == 0 {
                    updateScrollPermission(mainCanScroll: false, listCanScroll: true)
                } else {
                    switchToMainScroll(scrollView)
                }
            }
        } else {
            if isListCanScroll {
                showListIndicatorIfNeeded(scrollView)
                
                let headerHeight = headerHeight
                
                if floor(headerHeight) == 0 {
                    lockMainTableAtCriticalPoint()
                } else {
                    // 如果此时mainTableView并没有滑动，则禁止listView滑动
                    if mainTableView.contentOffset.y == 0 && floor(headerHeight) != 0 {
                        switchToMainScroll(scrollView)
                    }else { // 矫正mainTableView的位置
                        lockMainTableAtCriticalPoint()
                    }
                }
            } else {
                set(scrollView: scrollView, offset: .zero)
            }
        }
    }
    
    /// 处理主表滚动，驱动吸顶状态机与列表联动
    public func mainScrollViewDidScroll(scrollView: UIScrollView) {
        // 主表滚动时，根据临界点控制吸顶状态并与子列表滚动状态联动
        if !isBeginDragging {
            // 非拖拽阶段仅做状态修正，避免与手势驱动阶段的状态机互相覆盖
            if isRefreshHeader || isListNeedScroll {
                isRefreshHeader = false
                isListNeedScroll = false
            }else {
                listScrollViewOffsetFixed()
            }
            mainTableViewCanScrollUpdate()
            return
        }
        
        // 获取mainScrollView偏移量
        let offsetY = scrollView.contentOffset.y
        
        if isScrollToOriginal || isScrollToCritical {return}
        
        // 根据偏移量判断是否上滑到临界点
        if offsetY >= criticalPoint {
            isCriticalPoint = true
        }else {
            isCriticalPoint = false
        }
        
        // 无偏差临界点，对float值取整判断
        if !isCeilPoint {
            if abs(offsetY - criticalPoint) <= 0.5 {
                isCeilPoint = true
            }
        }
        
        if isCriticalPoint {
            // 上滑到临界点后，固定其位置
            lockMainTableAtCriticalPoint()
            updateScrollPermission(mainCanScroll: false, listCanScroll: true)
        }else {
            // 当滑动到无偏差临界点且不允许mainScrollView滑动时做处理
            if isCeilPoint && isDisableMainScrollInCeil {
                updateScrollPermission(mainCanScroll: false, listCanScroll: true)
                lockMainTableAtCriticalPoint()
            }else {
                if isDisableMainScrollInCeil {
                    syncOffsetsWhenNotCritical()
                }else {
                    // 如果允许列表刷新，且mainTableView的offsetY小于0 或者 当前列表的offsetY小于0，mainTableView不可滑动
                    if isAllowListRefresh && ((offsetY <= 0 && isMainCanScroll) || (currentListScrollView.contentOffset.y < 0 && isListCanScroll)) {
                        set(scrollView: scrollView, offset: .zero)
                    }else {
                        syncOffsetsWhenNotCritical()
                    }
                }
            }
        }
        mainTableViewCanScrollUpdate()
    }
    
    // MARK: - Private Methods
    /// 注册非懒加载列表的滚动回调，并缓存列表实例
    fileprivate func configListViewScroll() {
        guard let list = delegate.listView?(in: self) else { return }
        for (index, item) in list.enumerated() {
            item.listViewDidScroll { [weak self] scrollView in
                guard let self else { return }
                self.listScrollViewDidScroll(scrollView: scrollView)
            }
            validListDict[index] = item
        }
    }

    /// 统一更新主表与子列表的滚动控制权
    fileprivate func updateScrollPermission(mainCanScroll: Bool, listCanScroll: Bool) {
        isMainCanScroll = mainCanScroll
        isListCanScroll = listCanScroll
    }

    /// 切换到主表滚动：锁定子列表在顶部并隐藏其滚动指示器
    fileprivate func switchToMainScroll(_ listScrollView: UIScrollView) {
        updateScrollPermission(mainCanScroll: true, listCanScroll: false)
        set(scrollView: listScrollView, offset: .zero)
        hideListIndicatorIfNeeded(listScrollView)
    }

    /// 锁定主表在临界点，防止吸顶状态下被子列表带离
    fileprivate func lockMainTableAtCriticalPoint() {
        set(scrollView: mainTableView, offset: criticalOffset)
    }

    /// 非临界点时根据滚动控制权修正主表和列表偏移
    fileprivate func syncOffsetsWhenNotCritical() {
        if isMainCanScroll {
            // 未达到临界点，mainTableView可滑动，需要重置所有listScrollView的位置
            listScrollViewOffsetFixed()
        } else {
            // 未到达临界点，mainScrollView不可滑动，固定mainScrollView的位置
            mainScrollViewOffsetFixed()
        }
    }

    /// 按需显示子列表垂直指示器
    fileprivate func showListIndicatorIfNeeded(_ listScrollView: UIScrollView) {
        if isControlVerticalIndicator {
            listScrollView.showsVerticalScrollIndicator = true
        }
    }

    /// 按需隐藏子列表垂直指示器
    fileprivate func hideListIndicatorIfNeeded(_ listScrollView: UIScrollView) {
        if isControlVerticalIndicator {
            listScrollView.showsVerticalScrollIndicator = false
        }
    }

    /// 根据是否懒加载切换列表加载策略，并同步横向滚动手势列表
    fileprivate func applyListLoadingMode(reloadLazyContainer: Bool, lazyLoadEnabled: Bool? = nil) {
        let lazyLoadEnabled = lazyLoadEnabled ?? shouldLazyLoadListView()
        if lazyLoadEnabled {
            if reloadLazyContainer {
                listContainerView.reloadData()
            }
        } else {
            // 处理 listView 滑动
            configListViewScroll()
        }
        syncHorizontalScrollList(lazyLoadEnabled: lazyLoadEnabled)
    }

    /// 根据展示方式刷新主容器（cell 或 footer）
    fileprivate func reloadMainContainer() {
        if isShowInFooter {
            mainTableView.tableFooterView = getPageView()
            configPageView()
        } else {
            mainTableView.reloadData()
        }
    }

    /// 同步主表需要识别的横向滚动视图集合
    fileprivate func syncHorizontalScrollList(lazyLoadEnabled: Bool? = nil) {
        let lazyLoadEnabled = lazyLoadEnabled ?? shouldLazyLoadListView()
        var list = horizontalScrollViewList
        if lazyLoadEnabled {
            if list == nil {
                list = [listContainerView.scrollView]
            } else if list?.contains(where: { $0 === listContainerView.scrollView }) == false {
                list?.append(listContainerView.scrollView)
            }
        }
        mainTableView.horizontalScrollViewList = list
    }
    
    // 修正mainTableView的位置
    /// 固定主表到临界点偏移
    fileprivate func mainScrollViewOffsetFixed() {
        set(scrollView: mainTableView, offset: criticalOffset)
    }
    
    /// 将所有子列表偏移归零，保持主表主导滚动
    fileprivate func listScrollViewOffsetFixed() {
        if shouldLazyLoadListView() {
            validListDict.forEach {
                let scrollView = $0.value.listScrollView()
                set(scrollView: scrollView, offset: .zero)
                if isControlVerticalIndicator {
                    scrollView.showsVerticalScrollIndicator = false
                }
            }
        }else {
            if (!isLoaded) { return }
            guard let list = delegate.listView?(in: self) else { return }
            list.forEach {
                let scrollView = $0.listScrollView()
                set(scrollView: scrollView, offset: .zero)
                if isControlVerticalIndicator {
                    scrollView.showsVerticalScrollIndicator = false
                }
            }
        }
    }
    
    /// 回调主表滚动状态变化给外部
    fileprivate func mainTableViewCanScrollUpdate() {
        delegate.mainTableViewDidScroll?(mainTableView, isMainCanScroll: isMainCanScroll)
    }
    
    /// 返回当前是否应按懒加载模式处理列表
    fileprivate func shouldLazyLoadListView() -> Bool {
        let shouldLazyLoad = delegate.shouldLazyLoadList?(in: self)
        if shouldLazyLoad == true {
            return true
        } else {
            return isLazyLoadList
        }
    }
    
    /// 安全设置滚动偏移，避免重复赋值触发无效回调
    fileprivate func set(scrollView: UIScrollView, offset: CGPoint) {
        if !__CGPointEqualToPoint(scrollView.contentOffset, offset) {
            scrollView.contentOffset = offset
        }
    }
    
    /// 构建并返回承载 segmented 与列表容器的 pageView
    fileprivate func getPageView() -> UIView? {
        let width = frame.width == 0 ? UIScreen.main.bounds.width : frame.width
        var height = frame.height == 0 ? UIScreen.main.bounds.height : frame.height
        
        var pageView = pageView
        if shouldLazyLoadListView() {
            if (pageView == nil) {
                pageView = UIView()
            }
        } else {
            pageView = delegate.pageView?(in: self) ?? nil
        }
        height -= (isMainScrollDisabled ? headerHeight : ceilPointHeight)
        pageView?.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.pageView = pageView
        return pageView
    }
    
    /// 配置 pageView 内部的 segmented 与列表容器布局
    /// 无 `segmentedView` 时仍挂载 `listContainerView`（分段高度按 0 处理）
    fileprivate func configPageView() {
        guard shouldLazyLoadListView(), let pageView = getPageView() else { return }
        let width = pageView.frame.width
        let height = pageView.frame.height
        let segmentedView = delegate.segmentedView?(in: self)
        let segmentedHeight = segmentedView?.frame.height ?? 0
        if let segmentedView {
            pageView.addSubview(segmentedView)
        }
        listContainerView.frame = CGRect(x: 0, y: segmentedHeight, width: width, height: height - segmentedHeight)
        pageView.addSubview(listContainerView)
    }
    
    /// 自动查找当前页面中的横向滚动视图
    fileprivate func findHorizontalScrollViews() {
        allScrollViews.removeAll()
        findHorizontalScrollViews(mainTableView)
        mainTableView.horizontalScrollViewList = allScrollViews
    }
    
    /// 递归遍历子视图并收集可横向滚动的 scrollView
    fileprivate func findHorizontalScrollViews(_ view: UIView) {
        view.subviews.forEach {
            if let scrollView = $0 as? UIScrollView {
                if scrollView.contentSize.width > scrollView.frame.width {
                    allScrollViews.append(scrollView)
                }
            }
            if ($0.subviews.count > 0) {
                findHorizontalScrollViews($0)
            }
        }
    }
    
    /// 判断当前列表是否需要强制接管滚动
    fileprivate func isListScrollViewNeedScroll() -> Bool {
        var isNeedScroll = false
        validListDict.values.forEach {
            if $0.listScrollView() == currentListScrollView {
                isNeedScroll = $0.isListScrollViewNeedScroll?() ?? false
            }
        }
        if isNeedScroll {
            isListNeedScroll = true
            // 列表声明需要滚动时，强制主表进入临界点，避免滚动控制权错乱
            scrollToCriticalPoint(false)
        }
        return isNeedScroll
    }
}

extension ZHHPageScrollView: UITableViewDataSource, UITableViewDelegate {
    /// 返回主表行数（footer 模式下不使用 cell）
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isShowInFooter { return 0 }
        return isLoaded ? 1 : 0
    }
    
    /// 构建主表唯一内容 cell，并挂载 pageView
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.selectionStyle = .none
        cell.backgroundColor = .clear
        cell.contentView.backgroundColor = .clear
        delegate.pageScrollViewUpdateCell?(self, cell: cell)
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        if let pageView = getPageView() {
            cell.contentView.addSubview(pageView)
            configPageView()
        }
        delegate.pageScrollViewReloadCell?(self)
        return cell
    }
    
    /// 返回内容区域高度（总高度减去头部或吸顶高度）
    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if isShowInFooter { return 0 }
        var height = frame.height == 0 ? UIScreen.main.bounds.height : frame.height
        height -= (isMainScrollDisabled ? headerHeight : ceilPointHeight)
        return height
    }
    
    /// 转发主表滚动事件到内部状态机
    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
        mainScrollViewDidScroll(scrollView: scrollView)
    }
    
    /// 记录拖拽开始并修正动画切换中的状态位
    public func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        isBeginDragging = true
        if isScrollToOriginal {
            isScrollToOriginal = false
            isCeilPoint = false
        }
        
        if isScrollToCritical {
            isScrollToCritical = false
            isCeilPoint = true
        }
        
        delegate.mainTableViewWillBeginDragging?(scrollView)
    }
    
    /// 拖拽结束时更新拖拽状态并回调外部
    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            isBeginDragging = false
        }
        delegate.mainTableViewDidEndDragging?(scrollView, willDecelerate: decelerate)
    }
    
    /// 减速结束时清理拖拽状态并回调外部
    public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        isBeginDragging = false
        delegate.mainTableViewDidEndDecelerating?(scrollView)
    }
    
    /// 滚动动画结束后收敛状态并修正列表偏移
    public func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        delegate.mainTableViewDidEndScrollingAnimation?(scrollView)
        if isScrollToOriginal {
            isScrollToOriginal = false
            isCeilPoint = false
            
            // 修正listView偏移
            listScrollViewOffsetFixed()
        }
        
        if isScrollToCritical {
            isScrollToCritical = false
            isCeilPoint = true
        }
        
        mainTableViewCanScrollUpdate()
    }
}

extension ZHHPageScrollView: ZHHPageListContainerViewDelegate {
    /// 返回懒加载容器所需的列表总数
    public func numberOfLists(in listContainerView: ZHHPageListContainerView) -> Int {
        return delegate.numberOfLists?(in: self) ?? 0
    }
    
    /// 按索引初始化列表，优先复用缓存实例
    public func listContainerView(_ listContainerView: ZHHPageListContainerView, initListAt index: Int) -> ZHHPageListViewDelegate {
        if let cachedList = validListDict[index] {
            return cachedList
        }
        
        if let list = delegate.pageScrollView?(self, initListAtIndex: index) {
            list.listViewDidScroll(callBack: { [weak self ] scrollView in
                guard let self else { return }
                self.listScrollViewDidScroll(scrollView: scrollView)
            })
            validListDict[index] = list
            return list
        }
        
        assertionFailure("pageScrollView(_:initListAtIndex:) 必须返回有效列表")
        let placeholderList = ZHHPagePlaceholderListView()
        validListDict[index] = placeholderList
        return placeholderList
    }
    
    /// 列表显示后更新当前滚动列表并透传回调
    public func listContainerView(_ containerView: ZHHPageListContainerView, listDidAppearAt index: Int) {
        guard let list = validListDict[index] else { return }
        currentListScrollView = list.listScrollView()
        delegate.pageScrollViewListDidAppear?(self, at: index)
    }
    
    /// 返回列表容器使用的自定义滚动视图类型
    public func scrollViewClass(in listContainerView: ZHHPageListContainerView) -> AnyClass? {
        if let cls = delegate.scrollViewClassInListContainerView?(in: self) {
            return cls
        }
        return nil
    }
    
    /// 决定指定索引列表是否允许初始化
    public func listContainerView(_ listContainerView: ZHHPageListContainerView, canInitListAt index: Int) -> Bool {
        if let canInit = delegate.pageScrollViewListCanInit?(self, containerView: listContainerView, at: index) {
            return canInit
        }
        return true
    }
}

private final class ZHHPagePlaceholderListView: NSObject, ZHHPageListViewDelegate {
    private let scrollView = UIScrollView()
    
    /// 返回占位列表内部滚动视图
    func listScrollView() -> UIScrollView {
        scrollView
    }
    
    /// 占位实现：不处理滚动回调绑定
    func listViewDidScroll(callBack: @escaping (UIScrollView) -> ()) {
    }
    
    /// 返回占位列表视图
    func listView() -> UIView {
        scrollView
    }
}
