//
//  ExampleDemoListController.swift
//  ZHHPageScrollView
//
//  Created by 桃色三岁 on 04/04/2026.
//  Copyright (c) 2026 桃色三岁. All rights reserved.
//

import UIKit
import ZHHPageScrollView

/// 横向分页中的单页列表：内部 UITableView，通过 `listViewDidScroll` 把滚动交给 `ZHHPageScrollView` 联动
final class ExampleDemoListController: NSObject, ZHHPageListViewDelegate, UITableViewDelegate, UITableViewDataSource {

    private let tableView = UITableView(frame: .zero, style: .plain)
    /// 外层在 `scrollViewDidScroll` 里调用，用于主表与子列表吸顶联动
    private var scrollCallback: ((UIScrollView) -> Void)?
    private let tabTitle: String
    private let rowCount: Int

    init(tabTitle: String, rowCount: Int) {
        self.tabTitle = tabTitle
        self.rowCount = rowCount
        super.init()
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
    }

    /// 返回参与联动的纵向滚动视图
    func listScrollView() -> UIScrollView {
        tableView
    }

    /// 由 `ZHHPageScrollView` 注入，列表滚动时需转发
    func listViewDidScroll(callBack: @escaping (UIScrollView) -> Void) {
        scrollCallback = callBack
    }

    func listView() -> UIView {
        tableView
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        scrollCallback?(scrollView)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rowCount
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = "\(tabTitle) · 第 \(indexPath.row + 1) 行"
        return cell
    }
}
