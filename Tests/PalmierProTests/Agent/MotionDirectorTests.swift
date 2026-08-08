import Foundation
import Testing
@testable import PalmierPro

@Suite("Motion Director Tests")
@MainActor
struct MotionDirectorTests {

    @Test("Parse Intent from Natural Language Description")
    func testParseIntent() {
        let desc = "Fly in from left fast with punch scale, elastic bounce, rotation spin and motion blur"
        let intent = MotionDirectorEngine.parseIntent(desc)

        #expect(intent.enterFrom == .left)
        #expect(intent.entranceDurationFraction == 0.15)
        #expect(intent.scaleEntrance == .punchIn)
        #expect(intent.elasticOvershoot > 0)
        #expect(intent.rotation == 180)
        #expect(intent.motionBlur == true)
        #expect(intent.easing == .spring || intent.easing == .bounce)
    }

    @Test("Generate Motion Plan and Apply Keyframes")
    func testGenerateAndApplyPlan() {
        var clip = Clip(
            id: "clip-test-1",
            mediaRef: "asset-1",
            mediaType: .video,
            startFrame: 0,
            durationFrames: 60
        )

        let intent = MotionIntent(
            enterFrom: .left,
            entranceDurationFraction: 0.2,
            scaleEntrance: .punchIn,
            rotation: 180,
            shake: true,
            shakeAmplitude: 20,
            shakeFrames: 6,
            motionBlur: true,
            energyLevel: .explosive,
            easing: .spring
        )

        let plan = MotionDirectorEngine.generatePlan(intent: intent, clip: clip, fps: 30)

        #expect(!plan.positionKeyframes.isEmpty)
        #expect(!plan.scaleKeyframes.isEmpty)
        #expect(!plan.rotationKeyframes.isEmpty)
        #expect(!plan.opacityKeyframes.isEmpty)
        #expect(plan.motionBlurEnabled == true)
        #expect(!plan.effectsToApply.isEmpty)

        MotionDirectorEngine.applyPlan(plan, to: &clip)

        #expect(clip.positionTrack?.isActive == true)
        #expect(clip.scaleTrack?.isActive == true)
        #expect(clip.rotationTrack?.isActive == true)
        #expect(clip.opacityTrack?.isActive == true)
        #expect(clip.motionBlur?.isEnabled == true)
        #expect(clip.effects?.isEmpty == false)
    }

    @Test("motion_director tool execution preview and applied")
    func testMotionDirectorTool() async throws {
        let harness = ToolHarness()
        let clipId = "clip-target"
        var track = Track(type: .video)
        let clip = Clip(id: clipId, mediaRef: "asset-ref", mediaType: .video, startFrame: 0, durationFrames: 90)
        track.clips.append(clip)
        harness.editor.timeline.tracks = [track]

        // 1. Preview mode
        let previewResult = await harness.executor.execute(
            name: "motion_director",
            args: [
                "clip_id": clipId,
                "description": "Pop in from top with elastic bounce and motion blur",
                "preview_only": true
            ]
        )
        #expect(previewResult.isError == false)
        let previewText = ToolHarness.textOf(previewResult)
        #expect(previewText.contains("preview"))

        // Unmodified timeline clip after preview
        let clipAfterPreview = harness.editor.timeline.tracks[0].clips[0]
        #expect(clipAfterPreview.positionTrack == nil)

        // 2. Applied mode
        let applyResult = await harness.executor.execute(
            name: "motion_director",
            args: [
                "clip_id": clipId,
                "description": "Fly in from right fast with punch in and glow",
                "preview_only": false
            ]
        )
        #expect(applyResult.isError == false)

        let clipAfterApply = harness.editor.timeline.tracks[0].clips[0]
        #expect(clipAfterApply.positionTrack?.isActive == true)
        #expect(clipAfterApply.scaleTrack?.isActive == true)
    }
}
