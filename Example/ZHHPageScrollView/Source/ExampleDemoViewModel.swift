//
//  ExampleDemoViewModel.swift
//  ZHHPageScrollView
//
//  Created by 桃色三岁 on 04/04/2026.
//  Copyright (c) 2026 桃色三岁. All rights reserved.
//

import Foundation
import ZHHPageScrollView

/// 示例页 ViewModel：分段标题、列表行数、表头高度等数据，以及子列表实例创建
final class ExampleDemoViewModel {

    /// 与 JXSegmentedView 标题一一对应，同时决定横向列表页数
    let segmentedTitles = ["推荐", "热门", "关注", "附近", "最新"]
    /// 每个子列表展示的行数（演示用）
    let listRowCount = 40
    /// 主表头高度，需与 `headerView(in:)` 中 frame 一致
    let headerHeight: CGFloat = 260

    /// 懒加载列表数量，与 `segmentedTitles.count` 保持一致
    var listTabCount: Int {
        segmentedTitles.count
    }

    /// 按 tab 下标创建实现 `ZHHPageListViewDelegate` 的列表
    func listDelegate(forTab index: Int) -> ZHHPageListViewDelegate {
        let title = segmentedTitles.indices.contains(index) ? segmentedTitles[index] : ""
        return ExampleDemoListController(tabTitle: title, rowCount: listRowCount)
    }
}
