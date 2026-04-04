//
//  ExampleDemoViewController+PageScroll.swift
//  ZHHPageScrollView
//
//  Created by 桃色三岁 on 04/04/2026.
//  Copyright (c) 2026 桃色三岁. All rights reserved.
//

import UIKit
import ZHHPageScrollView

// MARK: - ZHHPageScrollViewDelegate（与主类分文件，便于阅读）

extension ExampleDemoViewController: ZHHPageScrollViewDelegate {

    /// 主表顶部头图区域
    func headerView(in pageScrollView: ZHHPageScrollView) -> UIView {
        let w = view.bounds.width > 0 ? view.bounds.width : UIScreen.main.bounds.width
        let v = UIView(frame: CGRect(x: 0, y: 0, width: w, height: viewModel.headerHeight))
        v.backgroundColor = UIColor.systemIndigo
        return v
    }

    /// 表头下方的分段条容器（内放 JXSegmentedView）
    func segmentedView(in pageScrollView: ZHHPageScrollView) -> UIView {
        let w = view.bounds.width > 0 ? view.bounds.width : UIScreen.main.bounds.width
        let h: CGFloat = 48
        let container = UIView(frame: CGRect(x: 0, y: 0, width: w, height: h))
        container.backgroundColor = .secondarySystemBackground
        segmentedView.removeFromSuperview()
        segmentedView.frame = CGRect(x: 0, y: 0, width: w, height: h)
        container.addSubview(segmentedView)
        return container
    }

    /// 横向列表页数
    func numberOfLists(in pageScrollView: ZHHPageScrollView) -> Int {
        viewModel.listTabCount
    }

    /// 懒加载创建某一页的列表代理
    func pageScrollView(_ pageScrollView: ZHHPageScrollView, initListAtIndex index: Int) -> ZHHPageListViewDelegate {
        viewModel.listDelegate(forTab: index)
    }

    /// 手指横向滑页结束后，同步 JX 选中态（与点击分段互为补充）
    func pageScrollViewListDidAppear(_ pageScrollView: ZHHPageScrollView, at index: Int) {
        if segmentedView.selectedIndex != index {
            segmentedView.selectItemAt(index: index)
        }
    }
}
