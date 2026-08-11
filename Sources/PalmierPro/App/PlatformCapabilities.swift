import Foundation

#if arch(x86_64) && BUNDLED_SPEECH
#error("BundledSpeech is not supported in Intel builds.")
#endif

enum PlatformArchitecture: String, Sendable {
    case arm64
    case x86_64
    case unsupported

    static var current: PlatformArchitecture {
        #if arch(arm64)
        .arm64
        #elseif arch(x86_64)
        .x86_64
        #else
        .unsupported
        #endif
    }
}

struct PlatformVersion: Comparable, Sendable {
    let major: Int
    let minor: Int
    let patch: Int

    init(major: Int, minor: Int = 0, patch: Int = 0) {
        self.major = major
        self.minor = minor
        self.patch = patch
    }

    init(_ version: OperatingSystemVersion) {
        self.init(
            major: version.majorVersion,
            minor: version.minorVersion,
            patch: version.patchVersion
        )
    }

    static func < (lhs: PlatformVersion, rhs: PlatformVersion) -> Bool {
        (lhs.major, lhs.minor, lhs.patch) < (rhs.major, rhs.minor, rhs.patch)
    }
}

enum PlatformFeature: String, CaseIterable, Sendable {
    case coreEditing
    case agentEditing
    case cloudGeneration
    case cloudTranscription
    case localTranscription
    case whisperServerTranscription
    case whisperCPPTranscription
    case mlxWhisperTranscription
    case voiceActivityDetection
    case audioDenoise
    case speakerIdentification
    case beatDetection
    case visualSearch
    case metalRendering
    case hdrExport
}

enum PlatformFeatureUnavailability: Equatable, Sendable {
    case requiresMacOS(Int)
    case requiresAppleSilicon
    case notIncludedInBuild
    case unsupportedArchitecture

    var diagnostic: String {
        switch self {
        case .requiresMacOS(let version):
            "Requires macOS \(version) or later."
        case .requiresAppleSilicon:
            "Requires a Mac with Apple silicon."
        case .notIncludedInBuild:
            "This feature is not included in this build."
        case .unsupportedArchitecture:
            "This Mac architecture is not supported."
        }
    }
}

enum PlatformFeatureSupport: Equatable, Sendable {
    case available
    case requiresRuntimeValidation
    case unavailable(PlatformFeatureUnavailability)

    var canAttempt: Bool {
        switch self {
        case .available, .requiresRuntimeValidation: true
        case .unavailable: false
        }
    }

    var unavailability: PlatformFeatureUnavailability? {
        guard case .unavailable(let reason) = self else { return nil }
        return reason
    }
}

struct PlatformCapabilities: Sendable {
    let architecture: PlatformArchitecture
    let macOSVersion: PlatformVersion
    let includesBundledSpeech: Bool

    static let current = PlatformCapabilities(
        architecture: .current,
        macOSVersion: PlatformVersion(ProcessInfo.processInfo.operatingSystemVersion),
        includesBundledSpeech: buildIncludesBundledSpeech
    )

    static let intelMacOS15Contract = PlatformCapabilities(
        architecture: .x86_64,
        macOSVersion: PlatformVersion(major: 15),
        includesBundledSpeech: false
    )

    func support(for feature: PlatformFeature) -> PlatformFeatureSupport {
        guard architecture != .unsupported else { return .unavailable(.unsupportedArchitecture) }
        guard macOSVersion >= PlatformVersion(major: 15) else { return .unavailable(.requiresMacOS(15)) }

        switch feature {
        case .coreEditing, .agentEditing, .cloudGeneration, .cloudTranscription, .beatDetection:
            return .available
        case .visualSearch, .metalRendering, .hdrExport, .whisperServerTranscription, .whisperCPPTranscription:
            return .requiresRuntimeValidation
        case .localTranscription:
            return macOSVersion >= PlatformVersion(major: 26)
                ? .available
                : .unavailable(.requiresMacOS(26))
        case .mlxWhisperTranscription:
            return architecture == .arm64
                ? .requiresRuntimeValidation
                : .unavailable(.requiresAppleSilicon)
        case .voiceActivityDetection, .audioDenoise, .speakerIdentification:
            guard architecture == .arm64 else { return .unavailable(.requiresAppleSilicon) }
            return includesBundledSpeech ? .available : .unavailable(.notIncludedInBuild)
        }
    }

    func canAttempt(_ feature: PlatformFeature) -> Bool {
        support(for: feature).canAttempt
    }

    func unavailableMessage(for feature: PlatformFeature) -> String? {
        support(for: feature).unavailability?.diagnostic
    }

    private static var buildIncludesBundledSpeech: Bool {
        #if BUNDLED_SPEECH
        true
        #else
        false
        #endif
    }
}
