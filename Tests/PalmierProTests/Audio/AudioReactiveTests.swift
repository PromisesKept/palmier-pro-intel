import Foundation
import Testing
@testable import PalmierPro

@Suite struct AudioReactiveTests {

    @Test func audioReactiveSpecCodable() throws {
        let spec = AudioReactiveSpec(
            frequencyBand: .bass,
            targetProperty: .scale,
            minOutput: 1.0,
            maxOutput: 1.5,
            threshold: 0.2,
            attackMs: 30,
            releaseMs: 150,
            sourceAudioClipId: "audio_clip_1",
            isActive: true
        )

        let encoder = JSONEncoder()
        let data = try encoder.encode(spec)

        let decoder = JSONDecoder()
        let decoded = try decoder.decode(AudioReactiveSpec.self, from: data)

        #expect(decoded.id == spec.id)
        #expect(decoded.frequencyBand == .bass)
        #expect(decoded.targetProperty == .scale)
        #expect(decoded.minOutput == 1.0)
        #expect(decoded.maxOutput == 1.5)
        #expect(decoded.threshold == 0.2)
        #expect(decoded.attackMs == 30)
        #expect(decoded.releaseMs == 150)
        #expect(decoded.sourceAudioClipId == "audio_clip_1")
        #expect(decoded.isActive == true)
    }

    @Test func customFrequencyBandRange() {
        let bass = AudioReactiveFrequencyBand.bass
        #expect(bass.rangeHz == 20.0...250.0)

        let mid = AudioReactiveFrequencyBand.midrange
        #expect(mid.rangeHz == 250.0...4000.0)

        let treble = AudioReactiveFrequencyBand.treble
        #expect(treble.rangeHz == 4000.0...20000.0)

        let custom = AudioReactiveFrequencyBand.custom(minHz: 100.0, maxHz: 500.0)
        #expect(custom.rangeHz == 100.0...500.0)
    }

    @Test func audioAnalysisEngineBakeScale() {
        var targetClip = Clip(
            id: "video_clip_1",
            mediaRef: "asset_video",
            mediaType: .video,
            startFrame: 0,
            durationFrames: 30
        )
        let sourceClip = Clip(
            id: "audio_clip_1",
            mediaRef: "asset_audio",
            mediaType: .audio,
            startFrame: 0,
            durationFrames: 30
        )

        let spec = AudioReactiveSpec(
            frequencyBand: .bass,
            targetProperty: .scale,
            minOutput: 1.0,
            maxOutput: 1.3,
            threshold: 0.1,
            attackMs: 20,
            releaseMs: 100,
            sourceAudioClipId: sourceClip.id,
            isActive: true
        )

        let bakedClip = AudioAnalysisEngine.bake(
            targetClip: targetClip,
            sourceClip: sourceClip,
            mediaAsset: nil,
            spec: spec,
            fps: 30
        )

        #expect(bakedClip.scaleTrack != nil)
        guard let track = bakedClip.scaleTrack else { return }
        #expect(track.keyframes.count == 30)
        #expect(bakedClip.audioReactiveSpecs?.count == 1)

        for kf in track.keyframes {
            #expect(kf.value.a >= 1.0 && kf.value.a <= 1.3)
            #expect(kf.value.b >= 1.0 && kf.value.b <= 1.3)
        }
    }

    @Test func audioAnalysisEngineBakeOpacityAndRotation() {
        let targetClip = Clip(
            id: "text_clip_1",
            mediaRef: "text_1",
            mediaType: .text,
            startFrame: 10,
            durationFrames: 60
        )
        let sourceClip = Clip(
            id: "audio_clip_1",
            mediaRef: "asset_audio",
            mediaType: .audio,
            startFrame: 0,
            durationFrames: 60
        )

        let opacitySpec = AudioReactiveSpec(
            frequencyBand: .midrange,
            targetProperty: .opacity,
            minOutput: 0.2,
            maxOutput: 1.0,
            threshold: 0.0,
            attackMs: 10,
            releaseMs: 50,
            sourceAudioClipId: sourceClip.id
        )

        let bakedOpacity = AudioAnalysisEngine.bake(
            targetClip: targetClip,
            sourceClip: sourceClip,
            mediaAsset: nil,
            spec: opacitySpec,
            fps: 30
        )

        #expect(bakedOpacity.opacityTrack?.keyframes.count == 60)
        if let opacityTrack = bakedOpacity.opacityTrack {
            for kf in opacityTrack.keyframes {
                #expect(kf.value >= 0.2 && kf.value <= 1.0)
            }
        }

        let rotationSpec = AudioReactiveSpec(
            frequencyBand: .treble,
            targetProperty: .rotation,
            minOutput: -15.0,
            maxOutput: 15.0,
            threshold: 0.05,
            attackMs: 15,
            releaseMs: 80,
            sourceAudioClipId: sourceClip.id
        )

        let bakedRotation = AudioAnalysisEngine.bake(
            targetClip: targetClip,
            sourceClip: sourceClip,
            mediaAsset: nil,
            spec: rotationSpec,
            fps: 30
        )

        #expect(bakedRotation.rotationTrack?.keyframes.count == 60)
        if let rotationTrack = bakedRotation.rotationTrack {
            for kf in rotationTrack.keyframes {
                #expect(kf.value >= -15.0 && kf.value <= 15.0)
            }
        }
    }
}
