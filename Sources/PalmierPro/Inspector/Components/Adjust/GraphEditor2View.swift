import SwiftUI

public enum GraphDisplayMode: String, CaseIterable, Identifiable {
    case valueGraph = "Value Graph"
    case speedGraph = "Speed Graph"
    public var id: String { rawValue }
}

public enum GraphParameter: String, CaseIterable, Identifiable {
    case opacity = "Opacity"
    case posX = "Position X"
    case posY = "Position Y"
    case scaleX = "Scale X"
    case scaleY = "Scale Y"
    case rotation = "Rotation"
    case blur = "Blur"
    case color = "Color"
    public var id: String { rawValue }
}

struct GraphEditor2View: View {
    @Environment(EditorViewModel.self) var editor
    @State private var parameter: GraphParameter = .opacity
    @State private var displayMode: GraphDisplayMode = .valueGraph
    @State private var selectedInterpolation: Interpolation = .smooth

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.smMd) {
            headerControls
            graphCanvas
            presetToolbar
        }
        .padding(AppTheme.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md)
                .fill(AppTheme.Background.baseColor.opacity(AppTheme.Opacity.medium))
        )
    }

    private var headerControls: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Picker(String(), selection: $parameter) {
                ForEach(GraphParameter.allCases) { param in
                    Text(param.rawValue).tag(param)
                }
            }
            .pickerStyle(.menu)

            Picker(String(), selection: $displayMode) {
                ForEach(GraphDisplayMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            Spacer()

            Button("Copy Curve") {
                KeyframeClipboard.shared.copiedInterpolation = selectedInterpolation
            }
            .buttonStyle(.capsule(.secondary, size: .small))

            Button("Paste Curve") {
                selectedInterpolation = KeyframeClipboard.shared.copiedInterpolation
            }
            .buttonStyle(.capsule(.secondary, size: .small))
        }
    }

    private var graphCanvas: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                // Background grid lines
                Path { p in
                    for x in stride(from: 0, to: size.width, by: 40) {
                        p.move(to: CGPoint(x: x, y: 0))
                        p.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    for y in stride(from: 0, to: size.height, by: 30) {
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: size.width, y: y))
                    }
                }
                .stroke(AppTheme.Border.subtleColor.opacity(0.3), lineWidth: 1)

                // Curve graph representation
                Path { p in
                    p.move(to: CGPoint(x: 0, y: size.height * 0.8))
                    let midY = displayMode == .speedGraph ? size.height * 0.3 : size.height * 0.2
                    p.addCurve(
                        to: CGPoint(x: size.width, y: midY),
                        control1: CGPoint(x: size.width * 0.4, y: size.height * 0.9),
                        control2: CGPoint(x: size.width * 0.6, y: size.height * 0.1)
                    )
                }
                .stroke(AppTheme.Accent.primary, lineWidth: AppTheme.BorderWidth.medium)
            }
        }
        .frame(height: 160)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                .strokeBorder(AppTheme.Border.subtleColor, lineWidth: 1)
        )
    }

    private var presetToolbar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.xs) {
                ForEach(Interpolation.allCases, id: \.self) { interp in
                    Button(interp.rawValue.capitalized) {
                        selectedInterpolation = interp
                    }
                    .buttonStyle(.capsule(selectedInterpolation == interp ? .prominent : .secondary, size: .small))
                }
            }
        }
    }
}
