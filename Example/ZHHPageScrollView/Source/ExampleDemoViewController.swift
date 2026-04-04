//
//  ExampleDemoViewController.swift
//  ZHHPageScrollView
//
//  Created by 桃色三岁 on 04/04/2026.
//  Copyright (c) 2026 桃色三岁. All rights reserved.
//

import UIKit
import ZHHPageScrollView
import JXSegmentedView

/// 示例页 View：布局 `ZHHPageScrollView`、JX 分段控件；业务数据来自 `viewModel`
final class ExampleDemoViewController: UIViewController {

    let viewModel = ExampleDemoViewModel()

    /// 主联动容器（表头 + 分段区 + 横向列表）
    private(set) var pageScrollView: ZHHPageScrollView!

    /// 嵌入 `segmentedView(in:)` 返回的容器内，并与 `listContainerView.scrollView` 绑定以实现指示器与横向联动
    let segmentedView = JXSegmentedView()

    private lazy var segmentedDataSource: JXSegmentedTitleDataSource = {
        let ds = JXSegmentedTitleDataSource()
        ds.titles = viewModel.segmentedTitles
        ds.titleNormalColor = .secondaryLabel
        ds.titleSelectedColor = .systemBlue
        ds.titleNormalFont = .systemFont(ofSize: 16)
        ds.titleSelectedFont = .systemFont(ofSize: 16, weight: .semibold)
        ds.isTitleColorGradientEnabled = true
        ds.itemSpacing = 20
        return ds
    }()

    private lazy var segmentedIndicator: JXSegmentedIndicatorLineView = {
        let line = JXSegmentedIndicatorLineView()
        line.indicatorColor = .systemBlue
        line.indicatorWidth = JXSegmentedViewAutomaticDimension
        return line
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        // 与库定位一致：分页联动滚动容器 + 吸顶能力（导航栏内宜短）
        title = "分页联动滚动 · 吸顶"
        view.backgroundColor = .systemBackground

        segmentedView.dataSource = segmentedDataSource
        segmentedView.indicators = [segmentedIndicator]
        segmentedView.backgroundColor = .secondarySystemBackground

        // 懒加载：按需创建各 tab 对应列表
        pageScrollView = ZHHPageScrollView(delegate: self)
        pageScrollView.isLazyLoadList = true
        pageScrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pageScrollView)

        NSLayoutConstraint.activate([
            pageScrollView.topAnchor.constraint(equalTo: view.topAnchor),
            pageScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pageScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pageScrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        pageScrollView.reloadData()

        // 下一轮 RunLoop 再绑横向 scrollView，避免此时列表容器尚未完成布局、宽高为 0
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.segmentedView.contentScrollView = self.pageScrollView.listContainerView.scrollView
            self.segmentedView.reloadData()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // 导航栏保留占位与侧滑返回，背景透明以便头图区域视觉上连贯
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        // 头图为深色时中间标题用浅色
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold),
        ]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
        navigationController?.navigationBar.isTranslucent = true
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationItem.standardAppearance = nil
        navigationItem.scrollEdgeAppearance = nil
        navigationItem.compactAppearance = nil
    }
}
