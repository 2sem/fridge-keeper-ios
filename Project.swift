import ProjectDescription

let bundlePrefix = "com.2sem.fridgekeeper"
let deploymentTargets: DeploymentTargets = .iOS("17.0")

let baseSettings: SettingsDictionary = [
    "SWIFT_VERSION": "5.0",
    "MARKETING_VERSION": "1.0.0",
    "CURRENT_PROJECT_VERSION": "1",
]

func framework(_ name: String, dependencies: [TargetDependency] = []) -> Target {
    .target(
        name: name,
        destinations: .iOS,
        product: .framework,
        bundleId: "\(bundlePrefix).\(name.lowercased())",
        deploymentTargets: deploymentTargets,
        sources: ["Sources/\(name)/**"],
        dependencies: dependencies,
        settings: .settings(base: baseSettings)
    )
}

func unitTests(_ name: String, testing target: String) -> Target {
    .target(
        name: name,
        destinations: .iOS,
        product: .unitTests,
        bundleId: "\(bundlePrefix).\(name.lowercased())",
        deploymentTargets: deploymentTargets,
        sources: ["Tests/\(name)/**"],
        dependencies: [.target(name: target)],
        settings: .settings(base: baseSettings)
    )
}

let project = Project(
    name: "FridgeKeeper",
    options: .options(
        defaultKnownRegions: ["ko", "en"],
        developmentRegion: "ko"
    ),
    settings: .settings(
        base: baseSettings,
        configurations: [
            .debug(name: "Debug", xcconfig: "Configs/App.xcconfig"),
            .release(name: "Release", xcconfig: "Configs/App.xcconfig"),
        ]
    ),
    targets: [
        .target(
            name: "FridgeKeeper",
            destinations: [.iPhone],
            product: .app,
            bundleId: bundlePrefix,
            deploymentTargets: deploymentTargets,
            infoPlist: .extendingDefault(with: [
                "CFBundleDisplayName": "냉장고 지킴이",
                "CFBundleShortVersionString": "$(MARKETING_VERSION)",
                "CFBundleVersion": "$(CURRENT_PROJECT_VERSION)",
                "CFBundleDevelopmentRegion": "ko",
                "UILaunchScreen": ["UIColorName": "LaunchBackground"],
                "UISupportedInterfaceOrientations": ["UIInterfaceOrientationPortrait"],
                "ITSAppUsesNonExemptEncryption": false,
                "NSCameraUsageDescription": "포장지에 적힌 소비기한을 사진으로 읽어요. 사진은 기기 밖으로 보내지 않아요.",
            ]),
            sources: ["Sources/App/**"],
            resources: ["Resources/App/**"],
            dependencies: [
                .target(name: "Presentation"),
                .target(name: "Data"),
                .target(name: "Domain"),
            ]
        ),
        framework("Domain"),
        framework("Data", dependencies: [.target(name: "Domain")]),
        framework("Presentation", dependencies: [.target(name: "Data"), .target(name: "Domain")]),
        unitTests("DomainTests", testing: "Domain"),
        unitTests("DataTests", testing: "Data"),
    ],
    schemes: [
        .scheme(
            name: "FridgeKeeper",
            shared: true,
            buildAction: .buildAction(targets: ["FridgeKeeper"]),
            testAction: .targets(["DomainTests", "DataTests"]),
            runAction: .runAction(executable: "FridgeKeeper")
        ),
        .scheme(
            name: "UnitTests",
            shared: true,
            buildAction: .buildAction(targets: ["DomainTests", "DataTests"]),
            testAction: .targets(["DomainTests", "DataTests"])
        ),
    ]
)
