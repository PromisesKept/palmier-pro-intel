import CoreImage
import Metal
import Testing

@testable import PalmierPro

@Suite("Intel Metal runtime", .serialized)
struct IntelMetalRuntimeTests {
    @Test(.enabled(if: PlatformArchitecture.current == .x86_64))
    func loadsEveryEditorKernelAndRendersOnTheIntelGPU() throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let context = CIContext(mtlDevice: device, options: [
            .workingColorSpace: NSNull(),
            .outputColorSpace: NSNull(),
        ])

        let generalKernels = [
            CIKernelLoader.kernel("Clarity", "clarityHaze"),
            CIKernelLoader.kernel("EdgeRounding", "edgeRounding"),
            CIKernelLoader.kernel("Glow", "glowComposite"),
            CIKernelLoader.kernel("GradeCurves", "gradeCurves"),
            CIKernelLoader.kernel("Grain", "grain"),
            CIKernelLoader.kernel("HueCurves", "hueCurves"),
            CIKernelLoader.kernel("LUTTetra", "lutTetra"),
            CIKernelLoader.kernel("Vignette", "vignette"),
        ]
        let colorKernels = [
            CIKernelLoader.colorKernel("ChromaKey", "chromaKey"),
            CIKernelLoader.colorKernel("Glow", "glowBright"),
            CIKernelLoader.colorKernel("HighlightsShadows", "highlightsShadows"),
            CIKernelLoader.colorKernel("Levels", "levels"),
            CIKernelLoader.colorKernel("Wheels", "wheels"),
        ]
        #expect(generalKernels.allSatisfy { $0 != nil })
        #expect(colorKernels.allSatisfy { $0 != nil })

        let source = CIImage(color: CIColor(red: 0.25, green: 0.5, blue: 0.75))
            .cropped(to: CGRect(x: 0, y: 0, width: 16, height: 16))
        let output = LevelsKernel.apply(source, blacks: 0.25, whites: 0.25)
        var pixels = [Float](repeating: 0, count: 16 * 16 * 4)
        context.render(
            output,
            toBitmap: &pixels,
            rowBytes: 16 * MemoryLayout<Float>.size * 4,
            bounds: output.extent,
            format: .RGBAf,
            colorSpace: nil
        )
        #expect(pixels.contains { $0.isFinite && $0 > 0 })
    }
}
