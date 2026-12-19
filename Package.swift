// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "reqmir",
    platforms: [
        .macOS("26.6"),
        // Placeholder until M2 decides which iOS versions ReqmirKit supports.
        .iOS(.v17),
    ],
    products: [
        .library(name: "ReqmirProtocol", targets: ["ReqmirProtocol"]),
        .library(name: "ReqmirKit", targets: ["ReqmirKit"]),
    ],
    targets: [
        .target(name: "ReqmirProtocol"),
        .target(name: "ReqmirKit", dependencies: ["ReqmirProtocol"]),
        .testTarget(name: "ReqmirProtocolTests", dependencies: ["ReqmirProtocol"]),
        .testTarget(name: "ReqmirKitTests", dependencies: ["ReqmirKit"]),
    ],
    swiftLanguageModes: [.v6]
)

// SwiftPM ignores warning settings when the package is a remote dependency, so apps that fetch
// ReqmirKit from its URL do not inherit these errors.
for target in package.targets {
    target.swiftSettings = (target.swiftSettings ?? []) + [.treatAllWarnings(as: .error)]
}
