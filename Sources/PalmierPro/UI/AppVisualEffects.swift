import SwiftUI

enum AppGlassStyle {
    case clear
    case regular
}

enum AppGlassShape {
    case rectangle
    case roundedRectangle(cornerRadius: CGFloat)
    case circle
}

enum AppGlassButtonStyle {
    case standard
    case prominent
}

struct AppGlassEffectContainer<Content: View>: View {
    private let spacing: CGFloat?
    private let content: Content

    init(spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    @ViewBuilder
    var body: some View {
        if #available(macOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content
            }
        } else {
            content
        }
    }
}

extension View {
    @ViewBuilder
    func appGlassEffect(_ style: AppGlassStyle = .regular, in shape: AppGlassShape) -> some View {
        if #available(macOS 26.0, *) {
            switch (style, shape) {
            case (.clear, .rectangle):
                glassEffect(.clear, in: Rectangle())
            case (.clear, .roundedRectangle(let cornerRadius)):
                glassEffect(.clear, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            case (.clear, .circle):
                glassEffect(.clear, in: Circle())
            case (.regular, .rectangle):
                glassEffect(.regular, in: Rectangle())
            case (.regular, .roundedRectangle(let cornerRadius)):
                glassEffect(.regular, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            case (.regular, .circle):
                glassEffect(.regular, in: Circle())
            }
        } else {
            switch (style, shape) {
            case (.clear, .rectangle):
                background(.ultraThinMaterial)
            case (.clear, .roundedRectangle(let cornerRadius)):
                background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            case (.clear, .circle):
                background(.ultraThinMaterial, in: Circle())
            case (.regular, .rectangle):
                background(.regularMaterial)
            case (.regular, .roundedRectangle(let cornerRadius)):
                background(.regularMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            case (.regular, .circle):
                background(.regularMaterial, in: Circle())
            }
        }
    }

    @ViewBuilder
    func appGlassButtonStyle(_ style: AppGlassButtonStyle) -> some View {
        if #available(macOS 26.0, *) {
            switch style {
            case .standard:
                buttonStyle(.glass)
            case .prominent:
                buttonStyle(.glassProminent)
            }
        } else {
            switch style {
            case .standard:
                buttonStyle(.bordered)
            case .prominent:
                buttonStyle(.borderedProminent)
            }
        }
    }

    @ViewBuilder
    func appGlassEffectID<ID: Hashable & Sendable>(_ id: ID?, in namespace: Namespace.ID) -> some View {
        if #available(macOS 26.0, *) {
            glassEffectID(id, in: namespace)
        } else {
            self
        }
    }

    @ViewBuilder
    func appSoftScrollEdgeEffect(for edges: Edge.Set) -> some View {
        if #available(macOS 26.0, *) {
            scrollEdgeEffectStyle(.soft, for: edges)
        } else {
            self
        }
    }
}
