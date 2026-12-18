// swift-tools-version:6.3

import PackageDescription

let compilerChecking: [SwiftSetting] = [
  .treatAllWarnings(as: .error),
  .enableUpcomingFeature("MemberImportVisibility"),
  .treatWarning("ExplicitSendable", as: .error),
  .strictMemorySafety(.when(traits: ["MemorySafetyAudit"])),
  .treatWarning("StrictMemorySafety", as: .warning, .when(traits: ["MemorySafetyAudit"])),
  .treatWarning("PerformanceHints", as: .warning, .when(traits: ["PerformanceAudit"])),
]

let appCompilerChecking: [SwiftSetting] =
  compilerChecking + [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
  ]

let package = Package(
  name: "Sumika",
  platforms: [
    .macOS(.v15)
  ],
  products: [
    .executable(name: "SumikaEval", targets: ["SumikaEval"]),
    .library(name: "SumikaCore", targets: ["SumikaCore"]),
    .library(name: "SumikaApp", targets: ["SumikaApp"]),
  ],
  traits: [
    .trait(name: "MemorySafetyAudit", description: "Diagnose unsafe operations in Sumika targets."),
    .trait(
      name: "PerformanceAudit",
      description: "Diagnose potential abstraction costs in Sumika targets."),
  ],
  dependencies: [
    .package(url: "https://github.com/ngutech21/anydoc-swift.git", exact: "0.2.3"),
    .package(url: "https://github.com/modelcontextprotocol/swift-sdk.git", exact: "0.12.1"),
    .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.13.5"),
    .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "603.0.0"),
    // Upstream deleted the 0.25.0 tag; pin the same commit by revision.
    .package(
      url: "https://github.com/tree-sitter/swift-tree-sitter",
      revision: "08ef81eb8620617b55b08868126707ad72bf754f"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-bash", exact: "0.25.1"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-css", exact: "0.25.0"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-html", exact: "0.23.2"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-json", exact: "0.24.8"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-python", exact: "0.25.0"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-typescript", exact: "0.23.2"),
    .package(url: "https://github.com/ml-explore/mlx-swift/", from: "0.31.6"),
    .package(url: "https://github.com/ml-explore/mlx-swift-lm", exact: "3.33.0"),
    .package(url: "https://github.com/aleroot/swift-tokenizers", from: "1.1.1"),
    .package(url: "https://github.com/huggingface/swift-huggingface", from: "1.0.0"),
    .package(url: "https://github.com/FluidInference/FluidAudio", from: "0.15.7"),
    .package(url: "https://github.com/migueldeicaza/SwiftTerm", from: "1.19.0"),
    .package(url: "https://github.com/swiftlang/swift-markdown.git", from: "0.8.0"),
    .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.9.4"),
    .package(url: "https://github.com/jpsim/Yams.git", from: "6.2.2"),

  ],
  targets: [
    .target(
      name: "SumikaCore",
      dependencies: [
        .product(name: "MCP", package: "swift-sdk"),
        .product(name: "SwiftSoup", package: "SwiftSoup"),
        .product(name: "Yams", package: "Yams"),
      ],
      swiftSettings: compilerChecking
    ),
    .target(
      name: "SumikaApp",
      dependencies: [
        "SumikaCore",
        "SumikaRuntimeMLX",
        .product(name: "AnyDocSwift", package: "anydoc-swift"),
        .product(name: "FluidAudio", package: "FluidAudio"),
        .product(name: "SwiftTerm", package: "SwiftTerm"),
        .product(name: "Markdown", package: "swift-markdown"),
        .product(name: "Sparkle", package: "Sparkle"),
        .product(name: "SwiftTreeSitter", package: "swift-tree-sitter"),
        .product(name: "TreeSitterBash", package: "tree-sitter-bash"),
        .product(name: "TreeSitterCSS", package: "tree-sitter-css"),
        .product(name: "TreeSitterHTML", package: "tree-sitter-html"),
        .product(name: "TreeSitterJSON", package: "tree-sitter-json"),
        .product(name: "TreeSitterPython", package: "tree-sitter-python"),
        .product(name: "TreeSitterTypeScript", package: "tree-sitter-typescript"),
        "TreeSitterCSSScanner",
        "TreeSitterPythonScanner",
      ],
      swiftSettings: appCompilerChecking
    ),
    .target(
      name: "SumikaRuntimeMLX",
      dependencies: [
        "SumikaCore",
        .product(name: "MLX", package: "mlx-swift"),
        .product(name: "MLXNN", package: "mlx-swift"),
        .product(name: "MLXLLM", package: "mlx-swift-lm"),
        .product(name: "MLXLMCommon", package: "mlx-swift-lm"),
        .product(name: "MLXVLM", package: "mlx-swift-lm"),
        .product(name: "Tokenizers", package: "swift-tokenizers"),
        .product(name: "HuggingFace", package: "swift-huggingface"),
      ],
      swiftSettings: compilerChecking
    ),
    .target(
      name: "TreeSitterCSSScanner",
      path: "Sources/TreeSitterCSSScanner",
      sources: ["scanner.c"],
      publicHeadersPath: "include",
      cSettings: [.headerSearchPath("include")]
    ),
    .target(
      name: "TreeSitterPythonScanner",
      path: "Sources/TreeSitterPythonScanner",
      sources: ["scanner.c"],
      publicHeadersPath: "include",
      cSettings: [.headerSearchPath("include")]
    ),
    .executableTarget(
      name: "SumikaEval",
      dependencies: ["SumikaCore", "SumikaRuntimeMLX"],
      swiftSettings: compilerChecking
    ),
    .testTarget(
      name: "SumikaEvalTests",
      dependencies: ["SumikaEval", "SumikaCore"],
      swiftSettings: compilerChecking
    ),
    .executableTarget(
      name: "DataModelGenerator",
      dependencies: [
        .product(name: "SwiftParser", package: "swift-syntax"),
        .product(name: "SwiftSyntax", package: "swift-syntax"),
      ],
      swiftSettings: compilerChecking
    ),
    .testTarget(
      name: "SumikaCoreTests",
      dependencies: [
        "SumikaCore",
        "SumikaTestSupport",
        .product(name: "MCP", package: "swift-sdk"),
      ],
      resources: [.process("Fixtures")],
      swiftSettings: compilerChecking
    ),
    .testTarget(
      name: "SumikaCoreIntegrationTests",
      dependencies: [
        "SumikaCore",
        "SumikaTestSupport",
      ],
      swiftSettings: compilerChecking
    ),
    .target(
      name: "SumikaTestSupport",
      path: "Tests/SumikaTestSupport",
      swiftSettings: compilerChecking
    ),
    .testTarget(
      name: "SumikaAppTests",
      dependencies: [
        "SumikaApp",
        "SumikaCore",
        "SumikaTestSupport",
      ],
      resources: [.process("Fixtures")],
      swiftSettings: appCompilerChecking
    ),
    .testTarget(
      name: "SumikaRuntimeMLXTests",
      dependencies: [
        "SumikaRuntimeMLX",
        "SumikaCore",
        "SumikaTestSupport",
        .product(name: "HuggingFace", package: "swift-huggingface"),
        .product(name: "MLX", package: "mlx-swift"),
        .product(name: "MLXLLM", package: "mlx-swift-lm"),
        .product(name: "MLXLMCommon", package: "mlx-swift-lm"),
        .product(name: "MLXNN", package: "mlx-swift"),
        .product(name: "MLXVLM", package: "mlx-swift-lm"),
        .product(name: "Tokenizers", package: "swift-tokenizers"),
      ],
      swiftSettings: appCompilerChecking
    ),
    .testTarget(
      name: "DataModelGeneratorTests",
      dependencies: [
        "DataModelGenerator",
        "SumikaTestSupport",
      ],
      swiftSettings: compilerChecking
    ),
  ]
)
