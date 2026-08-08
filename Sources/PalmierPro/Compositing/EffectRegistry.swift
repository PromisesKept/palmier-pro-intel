import CoreImage
import Foundation

struct EffectParamSpec: Sendable {
    let key: String
    let label: String
    let range: ClosedRange<Double>
    let defaultValue: Double
    let unit: String
}

/// Numeric/string param values resolved for one frame
struct ResolvedEffectParams: Sendable {
    let values: [String: Double]
    let strings: [String: String]
    var frame: Int = 0   // timeline frame, for effects that animate (e.g. grain)

    func value(_ key: String) -> Double { values[key] ?? 0 }
    func string(_ key: String) -> String? { strings[key] }
}

struct EffectDescriptor: Identifiable, Sendable {
    let id: String
    let displayName: String
    let category: String
    let params: [EffectParamSpec]
    let linearizes: Bool
    /// True for effects carrying a file resource (LUT) — drives the inspector row.
    let resourceKey: String?
    let apply: @Sendable (CIImage, ResolvedEffectParams, CGRect) -> CIImage

    init(id: String, displayName: String, category: String,
         params: [EffectParamSpec], linearizes: Bool = false, resourceKey: String? = nil,
         apply: @escaping @Sendable (CIImage, ResolvedEffectParams, CGRect) -> CIImage) {
        self.id = id
        self.displayName = displayName
        self.category = category
        self.params = params
        self.linearizes = linearizes
        self.resourceKey = resourceKey
        self.apply = apply
    }

    /// Default Effect instance for "Add Effect".
    func makeEffect() -> Effect {
        Effect(type: id, params: params.reduce(into: [:]) {
            $0[$1.key] = EffectParam(value: $1.defaultValue)
        })
    }

    func resolve(_ effect: Effect, atOffset offset: Int) -> ResolvedEffectParams {
        var values: [String: Double] = [:]
        for spec in params {
            let raw = effect.params[spec.key]?.resolved(at: offset, default: spec.defaultValue)
                ?? spec.defaultValue
            values[spec.key] = min(spec.range.upperBound, max(spec.range.lowerBound, raw))
        }
        let strings = effect.params.compactMapValues(\.string)
        return ResolvedEffectParams(values: values, strings: strings, frame: offset)
    }

    /// Full application incl. optional linear-light wrapping.
    func render(_ image: CIImage, effect: Effect, atOffset offset: Int) -> CIImage {
        let params = resolve(effect, atOffset: offset)
        let extent = image.extent
        var working = image
        if linearizes {
            working = working.applyingFilter("CISRGBToneCurveToLinear")
        }
        working = apply(working, params, extent)
        if linearizes {
            working = working.applyingFilter("CILinearToSRGBToneCurve")
        }
        return working
    }
}

enum EffectRegistry {

    static let all: [EffectDescriptor] = color + wheels + hueCurves + lut + curves + detail + blur + light + distort + stylize + stylize2 + key

    private static let color: [EffectDescriptor] = [
        EffectDescriptor(
            id: "color.exposure", displayName: "Exposure", category: "Color",
            params: [EffectParamSpec(key: "ev", label: "Exposure", range: -3...3,
                                     defaultValue: 0, unit: "")],
            linearizes: true,
            apply: { image, p, _ in
                image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: p.value("ev")])
            }
        ),
        EffectDescriptor(
            id: "color.contrast", displayName: "Contrast", category: "Color",
            params: [EffectParamSpec(key: "amount", label: "Contrast", range: 0.5...1.5,
                                     defaultValue: 1, unit: "")],
            apply: { image, p, _ in
                image.applyingFilter("CIColorControls", parameters: [
                    kCIInputContrastKey: p.value("amount"),
                ])
            }
        ),
        EffectDescriptor(
            id: "color.saturation", displayName: "Saturation", category: "Color",
            params: [EffectParamSpec(key: "amount", label: "Saturation", range: 0...2,
                                     defaultValue: 1, unit: "")],
            apply: { image, p, _ in
                image.applyingFilter("CIColorControls", parameters: [
                    kCIInputSaturationKey: p.value("amount"),
                ])
            }
        ),
        EffectDescriptor(
            id: "color.temperature", displayName: "Temperature & Tint", category: "Color",
            params: [
                EffectParamSpec(key: "temperature", label: "Temperature", range: 2000...11000,
                                defaultValue: 6500, unit: "K"),
                EffectParamSpec(key: "tint", label: "Tint", range: -100...100,
                                defaultValue: 0, unit: ""),
            ],
            apply: { image, p, _ in
                image.applyingFilter("CITemperatureAndTint", parameters: [
                    "inputNeutral": CIVector(x: p.value("temperature"), y: p.value("tint")),
                    "inputTargetNeutral": CIVector(x: 6500, y: 0),
                ])
            }
        ),
        EffectDescriptor(
            id: "color.highlightsShadows", displayName: "Highlights & Shadows", category: "Color",
            params: [
                EffectParamSpec(key: "highlights", label: "Highlights", range: -1...1,
                                defaultValue: 0, unit: ""),
                EffectParamSpec(key: "shadows", label: "Shadows", range: -1...1,
                                defaultValue: 0, unit: ""),
            ],
            apply: { image, p, _ in
                HighlightsShadowsKernel.apply(image, highlights: p.value("highlights"),
                                              shadows: p.value("shadows"))
            }
        ),
        EffectDescriptor(
            id: "color.blacksWhites", displayName: "Levels", category: "Color",
            params: [
                EffectParamSpec(key: "blacks", label: "Blacks", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "whites", label: "Whites", range: -1...1, defaultValue: 0, unit: ""),
            ],
            apply: { image, p, _ in
                LevelsKernel.apply(image, blacks: p.value("blacks"), whites: p.value("whites"))
            }
        ),
        EffectDescriptor(
            id: "color.vibrance", displayName: "Vibrance", category: "Color",
            params: [EffectParamSpec(key: "amount", label: "Vibrance", range: -1...1, defaultValue: 0, unit: "")],
            apply: { image, p, _ in
                image.applyingFilter("CIVibrance", parameters: ["inputAmount": p.value("amount")])
            }
        ),
    ]

    private static let wheels: [EffectDescriptor] = [
        EffectDescriptor(
            id: "color.wheels", displayName: "Color Wheels", category: "Color",
            params: [
                EffectParamSpec(key: "lift_x", label: "Lift", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "lift_y", label: "Lift", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "lift_m", label: "Lift", range: -0.5...0.5, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "gamma_x", label: "Gamma", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "gamma_y", label: "Gamma", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "gamma_m", label: "Gamma", range: 0.5...2, defaultValue: 1, unit: ""),
                EffectParamSpec(key: "gain_x", label: "Gain", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "gain_y", label: "Gain", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "gain_m", label: "Gain", range: 0.5...1.5, defaultValue: 1, unit: ""),
            ],
            apply: { image, p, _ in
                WheelsKernel.apply(image, params: p)
            }
        ),
    ]

    private static let hueCurves: [EffectDescriptor] = [
        EffectDescriptor(
            id: "color.hueCurves", displayName: "Hue Curves", category: "Color",
            params: [],
            apply: { image, p, _ in
                guard let json = p.string("curves"), let curves = HueCurves(json: json) else { return image }
                return HueCurveKernel.apply(image, curves: curves)
            }
        ),
    ]

    private static let lut: [EffectDescriptor] = [
        EffectDescriptor(
            id: "color.lut", displayName: "LUT", category: "Color",
            params: [EffectParamSpec(key: "intensity", label: "Intensity", range: 0...1,
                                     defaultValue: 1, unit: "")],
            resourceKey: "path",
            apply: { image, p, _ in
                guard let path = p.string("path"), let cube = LUTLoader.load(path: path) else { return image }
                return LUTTetraKernel.apply(image, cube: cube, key: path, intensity: p.value("intensity"))
            }
        ),
    ]

    private static let curves: [EffectDescriptor] = [
        EffectDescriptor(
            id: "color.curves", displayName: "Curves", category: "Color",
            params: [],
            apply: { image, p, _ in
                guard let json = p.string("curve"), let curve = GradeCurve(json: json) else { return image }
                return GradeCurveKernel.apply(image, curve: curve)
            }
        ),
    ]

    private static let blur: [EffectDescriptor] = [
        EffectDescriptor(
            id: "blur.gaussian", displayName: "Gaussian Blur", category: "Blur & Sharpen",
            params: [EffectParamSpec(key: "radius", label: "Radius", range: 0...100,
                                     defaultValue: 8, unit: "px")],
            apply: { image, p, extent in
                let radius = p.value("radius")
                guard radius > 0 else { return image }
                return image.clampedToExtent()
                    .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: radius])
                    .cropped(to: extent)
            }
        ),
        EffectDescriptor(
            id: "blur.sharpen", displayName: "Sharpen", category: "Blur & Sharpen",
            params: [EffectParamSpec(key: "amount", label: "Sharpness", range: 0...2,
                                     defaultValue: 0.4, unit: "")],
            apply: { image, p, extent in
                image.clampedToExtent()
                    .applyingFilter("CISharpenLuminance", parameters: [
                        kCIInputSharpnessKey: p.value("amount"),
                    ])
                    .cropped(to: extent)
            }
        ),
        EffectDescriptor(
            id: "blur.noiseReduction", displayName: "Noise Reduction", category: "Blur & Sharpen",
            params: [EffectParamSpec(key: "amount", label: "Noise Reduction", range: 0...1,
                                     defaultValue: 0, unit: "")],
            apply: { image, p, _ in
                let amount = p.value("amount")
                guard amount > 0 else { return image }
                return image.applyingFilter("CINoiseReduction", parameters: [
                    "inputNoiseLevel": amount * 0.1,
                    "inputSharpness": 0.4,
                ])
            }
        ),
        EffectDescriptor(
            id: "blur.motion", displayName: "Motion Blur", category: "Blur & Sharpen",
            params: [
                EffectParamSpec(key: "radius", label: "Motion Blur", range: 0...100,
                                defaultValue: 0, unit: "px"),
                EffectParamSpec(key: "angle", label: "Angle", range: -180...180,
                                defaultValue: 0, unit: "°"),
            ],
            apply: { image, p, extent in
                let radius = p.value("radius")
                guard radius > 0 else { return image }
                return image.clampedToExtent()
                    .applyingFilter("CIMotionBlur", parameters: [
                        kCIInputRadiusKey: radius,
                        kCIInputAngleKey: p.value("angle") * .pi / 180,
                    ])
                    .cropped(to: extent)
            }
        ),
    ]

    private static let stylize: [EffectDescriptor] = [
        EffectDescriptor(
            id: "stylize.invert", displayName: "Invert", category: "Stylize",
            params: [],
            apply: { image, _, _ in
                return image.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: -1, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: -1, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: -1, w: 0),
                    "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
                    "inputBiasVector": CIVector(x: 1, y: 1, z: 1, w: 0),
                ])
            }
        ),
        EffectDescriptor(
            id: "stylize.grain", displayName: "Film Grain", category: "Stylize",
            params: [
                EffectParamSpec(key: "amount", label: "Amount", range: 0...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "size", label: "Size", range: 0.5...4, defaultValue: 1.5, unit: ""),
            ],
            apply: { image, p, _ in
                GrainKernel.apply(image, amount: p.value("amount"), size: p.value("size"), frame: p.frame)
            }
        ),
        EffectDescriptor(
            id: "stylize.vignette", displayName: "Vignette", category: "Stylize",
            params: [
                EffectParamSpec(key: "amount", label: "Amount", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "midpoint", label: "Midpoint", range: 0...1, defaultValue: 0.5, unit: ""),
                EffectParamSpec(key: "roundness", label: "Roundness", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "feather", label: "Feather", range: 0...1, defaultValue: 0.5, unit: ""),
            ],
            apply: { image, p, extent in
                VignetteKernel.apply(image, extent: extent, amount: p.value("amount"),
                                     midpoint: p.value("midpoint"), roundness: p.value("roundness"),
                                     feather: p.value("feather"))
            }
        ),
        EffectDescriptor(
            id: "stylize.glow", displayName: "Glow", category: "Stylize",
            params: [
                EffectParamSpec(key: "intensity", label: "Glow", range: 0...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "radius", label: "Radius", range: 0...100, defaultValue: 20, unit: "px"),
                EffectParamSpec(key: "threshold", label: "Threshold", range: 0...1, defaultValue: 0.6, unit: ""),
                EffectParamSpec(key: "warmth", label: "Warmth", range: 0...1, defaultValue: 0, unit: ""),
            ],
            apply: { image, p, extent in
                GlowKernel.apply(image, extent: extent, intensity: p.value("intensity"),
                                 radius: p.value("radius"), threshold: p.value("threshold"),
                                 warmth: p.value("warmth"))
            }
        ),
    ]

    private static let detail: [EffectDescriptor] = [
        EffectDescriptor(
            id: "detail.clarity", displayName: "Clarity & Haze", category: "Detail",
            params: [
                EffectParamSpec(key: "clarity", label: "Clarity", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "dehaze", label: "Dehaze", range: -1...1, defaultValue: 0, unit: ""),
            ],
            apply: { image, p, extent in
                ClarityKernel.apply(image, extent: extent, clarity: p.value("clarity"), dehaze: p.value("dehaze"))
            }
        ),
    ]

    private static let key: [EffectDescriptor] = [
        EffectDescriptor(
            id: "key.chroma", displayName: "Chroma Key", category: "Key",
            params: [
                EffectParamSpec(key: "keyHue", label: "Key Hue", range: 0...1, defaultValue: 0.333, unit: ""),
                EffectParamSpec(key: "tolerance", label: "Tolerance", range: 0...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "softness", label: "Softness", range: 0...1, defaultValue: 0.1, unit: ""),
                EffectParamSpec(key: "spill", label: "Spill", range: 0...1, defaultValue: 0.5, unit: ""),
            ],
            apply: { image, p, _ in
                ChromaKeyKernel.apply(image, keyHue: p.value("keyHue"), tolerance: p.value("tolerance"),
                                      softness: p.value("softness"), spill: p.value("spill"))
            }
        ),
    ]

    private static let light: [EffectDescriptor] = [
        EffectDescriptor(
            id: "stylize.bloom", displayName: "Bloom", category: "Glow & Light",
            params: [
                EffectParamSpec(key: "intensity", label: "Intensity", range: 0...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "radius", label: "Radius", range: 0...150, defaultValue: 40, unit: "px"),
                EffectParamSpec(key: "softness", label: "Softness", range: 0...1, defaultValue: 0.5, unit: ""),
            ],
            apply: { image, p, extent in
                let intensity = p.value("intensity")
                guard intensity > 0 else { return image }
                let bright = image.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: 1, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: 1, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: 1, w: 0),
                    "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
                    "inputBiasVector": CIVector(x: -0.3, y: -0.3, z: -0.3, w: 0)
                ]).applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: 3.33, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: 3.33, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: 3.33, w: 0)
                ])
                let blurred = bright.clampedToExtent()
                    .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: p.value("radius")])
                    .cropped(to: extent)
                    .applyingFilter("CIColorMatrix", parameters: [
                        "inputRVector": CIVector(x: intensity, y: 0, z: 0, w: 0),
                        "inputGVector": CIVector(x: 0, y: intensity, z: 0, w: 0),
                        "inputBVector": CIVector(x: 0, y: 0, z: intensity, w: 0)
                    ])
                return blurred.applyingFilter("CIScreenBlendMode", parameters: [kCIInputBackgroundImageKey: image])
            }
        ),
        EffectDescriptor(
            id: "light.lensFlare", displayName: "Lens Flare", category: "Glow & Light",
            params: [
                EffectParamSpec(key: "intensity", label: "Intensity", range: 0...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "position_x", label: "X", range: 0...1, defaultValue: 0.5, unit: ""),
                EffectParamSpec(key: "position_y", label: "Y", range: 0...1, defaultValue: 0.3, unit: ""),
                EffectParamSpec(key: "halo_size", label: "Halo Size", range: 0...1, defaultValue: 0.3, unit: ""),
                EffectParamSpec(key: "streak_count", label: "Streaks", range: 0...12, defaultValue: 6, unit: ""),
            ],
            apply: { image, p, extent in
                let intensity = p.value("intensity")
                guard intensity > 0 else { return image }
                let center = CIVector(x: p.value("position_x") * extent.width, y: p.value("position_y") * extent.height)
                let star = CIFilter(name: "CIStarShineGenerator", parameters: [
                    "inputCenter": center,
                    "inputColor": CIColor(red: 1, green: 0.8, blue: 0.6),
                    "inputRadius": p.value("halo_size") * 100,
                    "inputCrossScale": 15,
                    "inputCrossAngle": 0,
                    "inputCrossOpacity": -2,
                    "inputCrossWidth": 2.5,
                    "inputEpsilon": -2
                ])?.outputImage?.cropped(to: extent) ?? CIImage.empty()
                let coloredStar = star.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: intensity, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: intensity, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: intensity, w: 0),
                    "inputAVector": CIVector(x: 0, y: 0, z: 0, w: intensity)
                ])
                let halo = coloredStar.applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 20]).cropped(to: extent)
                let flare = coloredStar.applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: halo])
                return flare.applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: image])
            }
        ),
        EffectDescriptor(
            id: "light.lightRays", displayName: "Light Rays", category: "Glow & Light",
            params: [
                EffectParamSpec(key: "intensity", label: "Intensity", range: 0...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "center_x", label: "X", range: 0...1, defaultValue: 0.5, unit: ""),
                EffectParamSpec(key: "center_y", label: "Y", range: 0...1, defaultValue: 0.5, unit: ""),
                EffectParamSpec(key: "radius", label: "Radius", range: 0...1, defaultValue: 0.5, unit: ""),
                EffectParamSpec(key: "count", label: "Count", range: 4...32, defaultValue: 16, unit: ""),
            ],
            apply: { image, p, extent in
                let intensity = p.value("intensity")
                guard intensity > 0 else { return image }
                let center = CIVector(x: p.value("center_x") * extent.width, y: p.value("center_y") * extent.height)
                let rays = image.applyingFilter("CIZoomBlur", parameters: [
                    kCIInputCenterKey: center,
                    "inputAmount": p.value("radius") * 200
                ]).applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: intensity, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: intensity, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: intensity, w: 0)
                ])
                return rays.applyingFilter("CIScreenBlendMode", parameters: [kCIInputBackgroundImageKey: image])
            }
        )
    ]

    private static let distort: [EffectDescriptor] = [
        EffectDescriptor(
            id: "distort.displacement", displayName: "Displacement", category: "Distortion",
            params: [
                EffectParamSpec(key: "amount", label: "Amount", range: 0...200, defaultValue: 0, unit: "px"),
                EffectParamSpec(key: "scale", label: "Scale", range: 0.1...5, defaultValue: 1, unit: ""),
                EffectParamSpec(key: "angle", label: "Angle", range: -180...180, defaultValue: 0, unit: "°")
            ],
            apply: { image, p, extent in
                let amount = p.value("amount")
                guard amount > 0 else { return image }
                let noise = CIFilter(name: "CIRandomGenerator")?.outputImage?
                    .applyingFilter("CIMultiplyCompositing", parameters: [
                        kCIInputBackgroundImageKey: CIImage(color: CIColor(red: 1, green: 1, blue: 1)).cropped(to: extent)
                    ]) ?? CIImage.empty()
                let scaledNoise = noise.applyingFilter("CIAffineTransform", parameters: [
                    kCIInputTransformKey: CGAffineTransform(scaleX: p.value("scale"), y: p.value("scale"))
                ]).cropped(to: extent)
                return image.applyingFilter("CIDisplacementDistortion", parameters: [
                    "inputDisplacementImage": scaledNoise,
                    kCIInputScaleKey: amount
                ]).cropped(to: extent)
            }
        ),
        EffectDescriptor(
            id: "distort.turbulence", displayName: "Turbulence", category: "Distortion",
            params: [
                EffectParamSpec(key: "amount", label: "Amount", range: 0...100, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "frequency", label: "Frequency", range: 0.001...0.05, defaultValue: 0.01, unit: ""),
                EffectParamSpec(key: "time", label: "Time", range: 0...1, defaultValue: 0, unit: "")
            ],
            apply: { image, p, _ in
                let amount = p.value("amount")
                guard amount > 0 else { return image }
                let extent = image.extent
                let w = extent.width
                return image.applyingFilter("CIWaveDistortion", parameters: [
                    kCIInputCenterKey: CIVector(x: extent.midX, y: extent.midY),
                    kCIInputRadiusKey: w * 0.5,
                    kCIInputAngleKey: Double(p.frame) * 0.1,
                    kCIInputScaleKey: amount,
                    "inputExtent": CIVector(cgRect: extent)
                ])
            }
        ),
        EffectDescriptor(
            id: "distort.ripple", displayName: "Ripple", category: "Distortion",
            params: [
                EffectParamSpec(key: "amount", label: "Amount", range: 0...100, defaultValue: 0, unit: "px"),
                EffectParamSpec(key: "wavelength", label: "Wavelength", range: 10...500, defaultValue: 100, unit: "px"),
                EffectParamSpec(key: "angle", label: "Angle", range: -180...180, defaultValue: 0, unit: "°")
            ],
            apply: { image, p, extent in
                let amount = p.value("amount")
                guard amount > 0 else { return image }
                return image.applyingFilter("CIRippleTransition", parameters: [
                    kCIInputCenterKey: CIVector(x: extent.midX, y: extent.midY),
                    "inputExtent": CIVector(cgRect: extent),
                    "inputScale": amount,
                    "inputWidth": p.value("wavelength"),
                    kCIInputAngleKey: p.value("angle") * .pi / 180,
                    kCIInputTimeKey: 0.5,
                    "inputShadingImage": CIImage.empty()
                ])
            }
        ),
        EffectDescriptor(
            id: "distort.lensDistortion", displayName: "Lens Distortion", category: "Distortion",
            params: [
                EffectParamSpec(key: "amount", label: "Amount", range: -1...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "center_x", label: "X", range: 0...1, defaultValue: 0.5, unit: ""),
                EffectParamSpec(key: "center_y", label: "Y", range: 0...1, defaultValue: 0.5, unit: "")
            ],
            apply: { image, p, extent in
                let amount = p.value("amount")
                guard amount != 0 else { return image }
                let center = CIVector(x: p.value("center_x") * extent.width, y: p.value("center_y") * extent.height)
                let radius = max(extent.width, extent.height)
                if amount > 0 {
                    return image.applyingFilter("CIBumpDistortion", parameters: [
                        kCIInputCenterKey: center,
                        kCIInputRadiusKey: radius,
                        kCIInputScaleKey: amount
                    ]).cropped(to: extent)
                } else {
                    return image.applyingFilter("CIPinchDistortion", parameters: [
                        kCIInputCenterKey: center,
                        kCIInputRadiusKey: radius,
                        kCIInputScaleKey: -amount
                    ]).cropped(to: extent)
                }
            }
        )
    ]

    private static let stylize2: [EffectDescriptor] = [
        EffectDescriptor(
            id: "stylize.chromaticAberration", displayName: "Chromatic Aberration", category: "Stylize",
            params: [
                EffectParamSpec(key: "amount", label: "Amount", range: 0...50, defaultValue: 0, unit: "px"),
                EffectParamSpec(key: "angle", label: "Angle", range: -180...180, defaultValue: 0, unit: "°")
            ],
            apply: { image, p, extent in
                let amount = p.value("amount")
                guard amount > 0 else { return image }
                let rad = p.value("angle") * .pi / 180
                let dx = amount * cos(rad)
                let dy = amount * sin(rad)
                let rImage = image.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: 1, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: 0, w: 0)
                ]).applyingFilter("CIAffineTransform", parameters: [
                    kCIInputTransformKey: CGAffineTransform(translationX: dx, y: dy)
                ])
                let gImage = image.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: 1, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: 0, w: 0)
                ])
                let bImage = image.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: 1, w: 0)
                ]).applyingFilter("CIAffineTransform", parameters: [
                    kCIInputTransformKey: CGAffineTransform(translationX: -dx, y: -dy)
                ])
                return rImage
                    .applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: gImage])
                    .applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: bImage])
                    .cropped(to: extent)
            }
        ),
        EffectDescriptor(
            id: "stylize.glitch", displayName: "Digital Glitch", category: "Stylize",
            params: [
                EffectParamSpec(key: "intensity", label: "Intensity", range: 0...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "block_size", label: "Block Size", range: 4...64, defaultValue: 16, unit: "px"),
                EffectParamSpec(key: "speed", label: "Speed", range: 1...30, defaultValue: 10, unit: "")
            ],
            apply: { image, p, extent in
                let intensity = p.value("intensity")
                guard intensity > 0 else { return image }
                var result = image
                let seed = UInt64(p.frame / Int(p.value("speed")))
                srand48(Int(seed))
                let bands = 5
                for _ in 0..<bands {
                    let y = drand48() * extent.height
                    let h = drand48() * p.value("block_size") * 4
                    let shift = (drand48() - 0.5) * 200 * intensity
                    let bandRect = CGRect(x: 0, y: y, width: extent.width, height: h)
                    let band = image.cropped(to: bandRect).applyingFilter("CIAffineTransform", parameters: [
                        kCIInputTransformKey: CGAffineTransform(translationX: shift, y: 0)
                    ])
                    result = band.applyingFilter("CISourceOverCompositing", parameters: [kCIInputBackgroundImageKey: result])
                }
                return result.cropped(to: extent)
            }
        ),
        EffectDescriptor(
            id: "stylize.scanlines", displayName: "Scanlines", category: "Stylize",
            params: [
                EffectParamSpec(key: "intensity", label: "Intensity", range: 0...1, defaultValue: 0, unit: ""),
                EffectParamSpec(key: "spacing", label: "Spacing", range: 2...20, defaultValue: 4, unit: "px"),
                EffectParamSpec(key: "softness", label: "Softness", range: 0...1, defaultValue: 0.3, unit: "")
            ],
            apply: { image, p, extent in
                let intensity = p.value("intensity")
                guard intensity > 0 else { return image }
                let stripes = CIFilter(name: "CIStripesGenerator", parameters: [
                    "inputCenter": CIVector(x: extent.midX, y: extent.midY),
                    "inputColor0": CIColor(red: 1, green: 1, blue: 1, alpha: 1),
                    "inputColor1": CIColor(red: 0, green: 0, blue: 0, alpha: 1),
                    "inputWidth": p.value("spacing") / 2
                ])?.outputImage?.cropped(to: extent) ?? CIImage.empty()
                let softened = stripes.applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: p.value("softness") * p.value("spacing")])
                
                let fadedStripes = softened.applyingFilter("CIColorMatrix", parameters: [
                    "inputAVector": CIVector(x: 0, y: 0, z: 0, w: intensity)
                ])
                return fadedStripes.applyingFilter("CIMultiplyCompositing", parameters: [kCIInputBackgroundImageKey: image]).cropped(to: extent)
            }
        ),
        EffectDescriptor(
            id: "stylize.pixelate", displayName: "Pixelate", category: "Stylize",
            params: [EffectParamSpec(key: "size", label: "Size", range: 1...200, defaultValue: 1, unit: "px")],
            apply: { image, p, extent in
                let size = p.value("size")
                guard size > 1 else { return image }
                return image.applyingFilter("CIPixellate", parameters: [
                    kCIInputScaleKey: size,
                    kCIInputCenterKey: CIVector(x: extent.midX, y: extent.midY)
                ]).cropped(to: extent)
            }
        ),
        EffectDescriptor(
            id: "stylize.posterize", displayName: "Posterize", category: "Stylize",
            params: [EffectParamSpec(key: "levels", label: "Levels", range: 2...32, defaultValue: 8, unit: "")],
            apply: { image, p, extent in
                let levels = p.value("levels")
                return image.applyingFilter("CIColorPosterize", parameters: ["inputLevels": levels]).cropped(to: extent)
            }
        ),
        EffectDescriptor(
            id: "stylize.dropShadow", displayName: "Drop Shadow", category: "Stylize",
            params: [
                EffectParamSpec(key: "opacity", label: "Opacity", range: 0...1, defaultValue: 0.6, unit: ""),
                EffectParamSpec(key: "blur", label: "Blur", range: 0...50, defaultValue: 10, unit: "px"),
                EffectParamSpec(key: "offset_x", label: "Offset X", range: -200...200, defaultValue: 4, unit: "px"),
                EffectParamSpec(key: "offset_y", label: "Offset Y", range: -200...200, defaultValue: 4, unit: "px")
            ],
            apply: { image, p, extent in
                let opacity = p.value("opacity")
                guard opacity > 0 else { return image }
                let shadow = image.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputAVector": CIVector(x: 0, y: 0, z: 0, w: opacity)
                ]).applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: p.value("blur")])
                  .applyingFilter("CIAffineTransform", parameters: [
                      kCIInputTransformKey: CGAffineTransform(translationX: p.value("offset_x"), y: -p.value("offset_y"))
                  ])
                return image.applyingFilter("CISourceOverCompositing", parameters: [kCIInputBackgroundImageKey: shadow])
            }
        ),
        EffectDescriptor(
            id: "stylize.innerGlow", displayName: "Inner Glow", category: "Stylize",
            params: [
                EffectParamSpec(key: "color_r", label: "Red", range: 0...1, defaultValue: 1, unit: ""),
                EffectParamSpec(key: "color_g", label: "Green", range: 0...1, defaultValue: 1, unit: ""),
                EffectParamSpec(key: "color_b", label: "Blue", range: 0...1, defaultValue: 1, unit: ""),
                EffectParamSpec(key: "opacity", label: "Opacity", range: 0...1, defaultValue: 0.5, unit: ""),
                EffectParamSpec(key: "blur", label: "Blur", range: 0...50, defaultValue: 8, unit: "px")
            ],
            apply: { image, p, extent in
                let opacity = p.value("opacity")
                guard opacity > 0 else { return image }
                let alphaMask = image.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: 0, w: 0),
                    "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1)
                ])
                let invertedMask = alphaMask.applyingFilter("CIColorInvert")
                let blurredMask = invertedMask.applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: p.value("blur")])
                
                let glowColor = blurredMask.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: 0, y: 0, z: 0, w: p.value("color_r")),
                    "inputGVector": CIVector(x: 0, y: 0, z: 0, w: p.value("color_g")),
                    "inputBVector": CIVector(x: 0, y: 0, z: 0, w: p.value("color_b")),
                    "inputAVector": CIVector(x: 0, y: 0, z: 0, w: opacity)
                ])
                let finalGlow = glowColor.applyingFilter("CIBlendWithMask", parameters: [
                    "inputMaskImage": alphaMask,
                    kCIInputBackgroundImageKey: CIImage.empty()
                ])
                return finalGlow.applyingFilter("CIMultiplyCompositing", parameters: [kCIInputBackgroundImageKey: image]).cropped(to: extent)
            }
        ),
        EffectDescriptor(
            id: "stylize.colorize", displayName: "Colorize", category: "Stylize",
            params: [
                EffectParamSpec(key: "hue", label: "Hue", range: 0...1, defaultValue: 0.6, unit: ""),
                EffectParamSpec(key: "saturation", label: "Saturation", range: 0...1, defaultValue: 0.5, unit: ""),
                EffectParamSpec(key: "luminosity", label: "Luminosity", range: 0...1, defaultValue: 0.5, unit: "")
            ],
            apply: { image, p, extent in
                let sepia = image.applyingFilter("CISepiaTone", parameters: [kCIInputIntensityKey: 1.0])
                let hueTarget = p.value("hue") * 2 * .pi // mapped to radians, CIHueAdjust uses radians
                return sepia.applyingFilter("CIHueAdjust", parameters: ["inputAngle": hueTarget]).cropped(to: extent)
            }
        )
    ]


    static let byId: [String: EffectDescriptor] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )

    static func descriptor(id: String) -> EffectDescriptor? { byId[id] }

    /// Canonical order the always-on adjustment sections insert their effects in.
    static let canonicalOrder: [String] = [
        "color.exposure", "color.contrast", "color.highlightsShadows", "color.blacksWhites",
        "color.temperature", "color.vibrance", "color.saturation", "color.wheels", "color.curves",
        "color.hueCurves", "color.lut", "detail.clarity", "key.chroma", "blur.gaussian", "blur.sharpen",
        "blur.noiseReduction", "blur.motion", "stylize.invert", "stylize.grain", "stylize.vignette",
        "stylize.glow", "stylize.bloom", "light.lensFlare", "light.lightRays", "distort.displacement",
        "distort.turbulence", "distort.ripple", "distort.lensDistortion", "stylize.chromaticAberration",
        "stylize.glitch", "stylize.scanlines", "stylize.pixelate", "stylize.posterize", "stylize.dropShadow",
        "stylize.innerGlow", "stylize.colorize"
    ]

    static func insertIndex(_ effects: [Effect], for id: String) -> Int {
        let rank = canonicalOrder.firstIndex(of: id) ?? Int.max
        return effects.firstIndex { (canonicalOrder.firstIndex(of: $0.type) ?? Int.max) > rank } ?? effects.count
    }
}
