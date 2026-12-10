// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ZHHPageScrollView",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(name: "ZHHPageScrollView", targets: ["ZHHPageScrollView"])
    ],
    targets: [
        .target(
            name: "ZHHPageScrollView",
            path: "ZHHPageScrollView/Classes",
            exclude: ["PrivacyInfo.xcprivacy"],
            resources: [
                .copy("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
