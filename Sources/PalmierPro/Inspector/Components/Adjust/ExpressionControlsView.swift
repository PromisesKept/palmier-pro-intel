import SwiftUI

struct ExpressionControlsView: View {
    @Binding var controls: [ExpressionControl]
    var onChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Text("Expression Controls")
                    .font(.system(size: AppTheme.FontSize.xs, weight: AppTheme.FontWeight.semibold))
                    .foregroundColor(AppTheme.Text.secondaryColor)
                Spacer()
                Button("+ Add Control") {
                    controls.append(ExpressionControl(name: "Slider \(controls.count + 1)", type: .slider))
                    onChange()
                }
                .buttonStyle(.capsule(.secondary, size: .small))
            }

            ForEach($controls) { $ctrl in
                HStack(spacing: AppTheme.Spacing.sm) {
                    Text(ctrl.name)
                        .font(.system(size: AppTheme.FontSize.xs))
                        .frame(width: 80, alignment: .leading)

                    switch ctrl.type {
                    case .slider:
                        Slider(value: $ctrl.numberValue, in: 0...100) { _ in onChange() }
                        Text(String(format: "%.1f", ctrl.numberValue))
                            .font(.system(size: AppTheme.FontSize.xxs))
                            .frame(width: 35)

                    case .angle:
                        Slider(value: $ctrl.numberValue, in: 0...360) { _ in onChange() }
                        Text("\(Int(ctrl.numberValue))°")
                            .font(.system(size: AppTheme.FontSize.xxs))
                            .frame(width: 35)

                    case .checkbox:
                        Toggle(String(), isOn: $ctrl.boolValue)
                            .labelsHidden()
                            .onChange(of: ctrl.boolValue) { _, _ in onChange() }

                    case .color:
                        ColorPicker(String(), selection: Binding(
                            get: { Color(red: ctrl.colorValue.r, green: ctrl.colorValue.g, blue: ctrl.colorValue.b) },
                            set: { c in
                                if let components = c.cgColor?.components, components.count >= 3 {
                                    ctrl.colorValue = TextStyle.RGBA(r: Double(components[0]), g: Double(components[1]), b: Double(components[2]), a: 1.0)
                                    onChange()
                                }
                            }
                        ))
                        .labelsHidden()

                    case .point:
                        HStack(spacing: 4) {
                            Text("X").font(.system(size: AppTheme.FontSize.xxs)).foregroundColor(AppTheme.Text.secondaryColor)
                            TextField("X", value: $ctrl.pointValue.x, formatter: NumberFormatter())
                                .textFieldStyle(.roundedBorder)
                            Text("Y").font(.system(size: AppTheme.FontSize.xxs)).foregroundColor(AppTheme.Text.secondaryColor)
                            TextField("Y", value: $ctrl.pointValue.y, formatter: NumberFormatter())
                                .textFieldStyle(.roundedBorder)
                        }
                    }
                }
            }
        }
        .padding(AppTheme.Spacing.xs)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                .fill(AppTheme.Background.baseColor.opacity(AppTheme.Opacity.subtle))
        )
    }
}
