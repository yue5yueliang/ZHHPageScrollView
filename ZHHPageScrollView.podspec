Pod::Spec.new do |s|
  s.name             = 'ZHHPageScrollView'
  s.version          = '0.0.4'
  s.summary          = '分页联动滚动容器：主表头、分段与多子列表一体滚动，支持吸顶与懒加载。'
  s.description      = <<-DESC
以「分页滚动容器」整合主表头、分段栏与多个子列表（UITableView / UICollectionView 等）的纵向联动；
上滑至临界点后分段区域吸顶，并在主表与子列表之间切换滚动主导权；子列表支持懒加载与横向分页容器。
                       DESC

  s.homepage         = 'https://github.com/yue5yueliang/ZHHPageScrollView'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { '136769890@qq.com' => '桃色三岁' }
  s.source           = { :git => 'https://github.com/yue5yueliang/ZHHPageScrollView.git', :tag => s.version.to_s }

  s.ios.deployment_target = '15.0'
  s.swift_versions = ['5.0']

  s.source_files = 'ZHHPageScrollView/Classes/**/*.{swift}'
  s.resources = 'ZHHPageScrollView/Classes/PrivacyInfo.xcprivacy'
  s.frameworks = 'UIKit'
end
