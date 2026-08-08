import Foundation
import AVFoundation
import Accelerate

enum AudioAnalysisEngine {

    /// Bakes audio frequency energy into target clip's keyframe track over duration.
    /// File I/O and audio decoding run off the main thread.
    static func bake(
        targetClip: Clip,
        sourceClip: Clip,
        mediaAsset: MediaAsset?,
        spec: AudioReactiveSpec,
        fps: Int = 30
    ) -> Clip {
        var clip = targetClip
        let frameCount = max(1, clip.durationFrames)
        let effectiveFps = Double(max(1, fps))

        // Try reading PCM audio samples from source audio media file off main thread
        let pcmBuffer: AudioPCMData? = {
            guard let mediaAsset, mediaAsset.url.isFileURL,
                  FileManager.default.fileExists(atPath: mediaAsset.url.path) else {
                return nil
            }
            return AudioPCMData(fileURL: mediaAsset.url)
        }()

        // Compute raw energy values per timeline frame
        var rawEnergies = [Double](repeating: 0.0, count: frameCount)

        if let pcm = pcmBuffer, pcm.sampleRate > 0, !pcm.samples.isEmpty {
            for offset in 0..<frameCount {
                let timelineFrame = clip.startFrame + offset
                let sourceOffsetInFrames = timelineFrame - sourceClip.startFrame
                let audioTimeSeconds = (Double(sourceOffsetInFrames + sourceClip.trimStartFrame) * sourceClip.speed) / effectiveFps

                if audioTimeSeconds >= 0 {
                    let centerSample = Int(audioTimeSeconds * pcm.sampleRate)
                    rawEnergies[offset] = analyzeSpectrumEnergy(
                        samples: pcm.samples,
                        sampleRate: pcm.sampleRate,
                        centerSample: centerSample,
                        fftSize: 1024,
                        band: spec.frequencyBand
                    )
                } else {
                    rawEnergies[offset] = 0.0
                }
            }
        } else {
            // Fallback: procedural FFT band energy generation per frame
            for offset in 0..<frameCount {
                let timelineFrame = clip.startFrame + offset
                rawEnergies[offset] = proceduralBandEnergy(
                    frame: timelineFrame,
                    fps: effectiveFps,
                    band: spec.frequencyBand
                )
            }
        }

        // Apply thresholding & attack/release smoothing
        let dt = 1.0 / effectiveFps
        let attackAlpha: Double = spec.attackMs > 0 ? (1.0 - exp(-dt / (spec.attackMs / 1000.0))) : 1.0
        let releaseAlpha: Double = spec.releaseMs > 0 ? (1.0 - exp(-dt / (spec.releaseMs / 1000.0))) : 1.0
        let threshold = max(0.0, min(1.0, spec.threshold))

        var smoothedEnergies = [Double](repeating: 0.0, count: frameCount)
        var currentEnergy: Double = 0.0

        for offset in 0..<frameCount {
            let raw = rawEnergies[offset]
            let threshEnergy: Double
            if threshold > 0 {
                if raw < threshold {
                    threshEnergy = 0.0
                } else {
                    threshEnergy = min(1.0, (raw - threshold) / (1.0 - threshold))
                }
            } else {
                threshEnergy = min(1.0, max(0.0, raw))
            }

            if threshEnergy > currentEnergy {
                currentEnergy += attackAlpha * (threshEnergy - currentEnergy)
            } else {
                currentEnergy += releaseAlpha * (threshEnergy - currentEnergy)
            }
            smoothedEnergies[offset] = min(1.0, max(0.0, currentEnergy))
        }

        // Bake outputs into KeyframeTracks
        let minOut = spec.minOutput
        let maxOut = spec.maxOutput

        switch spec.targetProperty {
        case .scale:
            var keyframes: [Keyframe<AnimPair>] = []
            for offset in 0..<frameCount {
                let val = minOut + smoothedEnergies[offset] * (maxOut - minOut)
                keyframes.append(Keyframe(frame: offset, value: AnimPair(a: val, b: val), interpolationOut: .linear))
            }
            clip.scaleTrack = KeyframeTrack(keyframes: keyframes)

        case .opacity:
            var keyframes: [Keyframe<Double>] = []
            for offset in 0..<frameCount {
                let val = minOut + smoothedEnergies[offset] * (maxOut - minOut)
                keyframes.append(Keyframe(frame: offset, value: val, interpolationOut: .linear))
            }
            clip.opacityTrack = KeyframeTrack(keyframes: keyframes)

        case .rotation:
            var keyframes: [Keyframe<Double>] = []
            for offset in 0..<frameCount {
                let val = minOut + smoothedEnergies[offset] * (maxOut - minOut)
                keyframes.append(Keyframe(frame: offset, value: val, interpolationOut: .linear))
            }
            clip.rotationTrack = KeyframeTrack(keyframes: keyframes)

        case .positionX:
            var keyframes: [Keyframe<AnimPair>] = []
            let basePos = clip.transform
            for offset in 0..<frameCount {
                let existingY = clip.positionTrack?.sample(at: offset, fallback: AnimPair(a: basePos.centerX, b: basePos.centerY)).b ?? basePos.centerY
                let posX = minOut + smoothedEnergies[offset] * (maxOut - minOut)
                keyframes.append(Keyframe(frame: offset, value: AnimPair(a: posX, b: existingY), interpolationOut: .linear))
            }
            clip.positionTrack = KeyframeTrack(keyframes: keyframes)

        case .positionY:
            var keyframes: [Keyframe<AnimPair>] = []
            let basePos = clip.transform
            for offset in 0..<frameCount {
                let existingX = clip.positionTrack?.sample(at: offset, fallback: AnimPair(a: basePos.centerX, b: basePos.centerY)).a ?? basePos.centerX
                let posY = minOut + smoothedEnergies[offset] * (maxOut - minOut)
                keyframes.append(Keyframe(frame: offset, value: AnimPair(a: existingX, b: posY), interpolationOut: .linear))
            }
            clip.positionTrack = KeyframeTrack(keyframes: keyframes)

        case .effectParam:
            var keyframes: [Keyframe<Double>] = []
            for offset in 0..<frameCount {
                let val = minOut + smoothedEnergies[offset] * (maxOut - minOut)
                keyframes.append(Keyframe(frame: offset, value: val, interpolationOut: .linear))
            }

            if var effects = clip.effects, !effects.isEmpty {
                var effectIndex: Int?
                if let effectId = spec.targetEffectId, !effectId.isEmpty {
                    effectIndex = effects.firstIndex(where: { $0.id == effectId })
                }
                if effectIndex == nil, let paramName = spec.targetEffectParamName {
                    effectIndex = effects.firstIndex(where: { $0.params.keys.contains(paramName) })
                }
                if effectIndex == nil {
                    effectIndex = 0
                }

                if let idx = effectIndex {
                    var effect = effects[idx]
                    let paramName = spec.targetEffectParamName ?? effect.params.keys.sorted().first ?? "amount"
                    var param = effect.params[paramName] ?? EffectParam()
                    param.track = KeyframeTrack(keyframes: keyframes)
                    effect.params[paramName] = param
                    effects[idx] = effect
                    clip.effects = effects
                }
            }
        }

        // Store active AudioReactiveSpec on target clip
        if clip.audioReactiveSpecs == nil {
            clip.audioReactiveSpecs = []
        }
        if let existingIdx = clip.audioReactiveSpecs?.firstIndex(where: { $0.id == spec.id }) {
            clip.audioReactiveSpecs?[existingIdx] = spec
        } else {
            clip.audioReactiveSpecs?.append(spec)
        }

        return clip
    }

    // MARK: - Spectrum Analysis with Accelerate FFT

    private static func analyzeSpectrumEnergy(
        samples: [Float],
        sampleRate: Double,
        centerSample: Int,
        fftSize: Int,
        band: AudioReactiveFrequencyBand
    ) -> Double {
        guard !samples.isEmpty, sampleRate > 0 else { return 0.0 }

        let halfWindow = fftSize / 2
        var windowed = [Float](repeating: 0, count: fftSize)
        for i in 0..<fftSize {
            let srcIdx = centerSample - halfWindow + i
            if srcIdx >= 0 && srcIdx < samples.count {
                windowed[i] = samples[srcIdx]
            }
        }

        // Apply Hanning Window
        var window = [Float](repeating: 0, count: fftSize)
        vDSP_hann_window(&window, vDSP_Length(fftSize), Int32(vDSP_HanningWindow))
        vDSP_vmul(windowed, 1, window, 1, &windowed, 1, vDSP_Length(fftSize))

        let log2n = vDSP_Length(log2(Double(fftSize)))
        guard let fft = vDSP.RealFFT(log2n: log2n) else { return 0.0 }

        var realOutput = [Float](repeating: 0, count: fftSize / 2)
        var imagOutput = [Float](repeating: 0, count: fftSize / 2)

        realOutput.withUnsafeMutableBufferPointer { realPtr in
            imagOutput.withUnsafeMutableBufferPointer { imagPtr in
                var splitComplex = DSPSplitComplex(realp: realPtr.baseAddress!, imagp: imagPtr.baseAddress!)
                fft.forward(input: windowed, output: &splitComplex)
            }
        }

        let binHz = sampleRate / Double(fftSize)
        let range = band.rangeHz
        let minBin = max(0, min(fftSize / 2 - 1, Int(floor(range.lowerBound / binHz))))
        let maxBin = max(minBin, min(fftSize / 2 - 1, Int(ceil(range.upperBound / binHz))))

        var sumMag: Double = 0.0
        var count: Double = 0.0
        for bin in minBin...maxBin {
            let r = Double(realOutput[bin])
            let i = Double(imagOutput[bin])
            sumMag += sqrt(r * r + i * i)
            count += 1.0
        }

        let avgMag = count > 0 ? (sumMag / count) : 0.0
        return min(1.0, max(0.0, avgMag / (Double(fftSize) / 8.0)))
    }

    // MARK: - Procedural Fallback Energy Generator

    private static func proceduralBandEnergy(
        frame: Int,
        fps: Double,
        band: AudioReactiveFrequencyBand
    ) -> Double {
        let t = Double(frame) / fps
        let val: Double
        switch band {
        case .bass:
            let beat1 = pow(max(0.0, sin(2.0 * .pi * t * 2.0)), 6.0)
            let beat2 = pow(max(0.0, cos(2.0 * .pi * t * 1.0)), 4.0) * 0.5
            val = min(1.0, beat1 + beat2)
        case .midrange:
            let m1 = (sin(2.0 * .pi * t * 3.5) + 1.0) / 2.0
            let m2 = (cos(2.0 * .pi * t * 1.2) + 1.0) / 2.0
            val = m1 * m2
        case .treble:
            let t1 = pow(max(0.0, sin(2.0 * .pi * t * 8.0)), 2.0)
            let t2 = (sin(2.0 * .pi * t * 13.0) + 1.0) / 4.0
            val = min(1.0, t1 + t2)
        case .custom(let minHz, let maxHz):
            let centerFreq = (minHz + maxHz) / 2.0
            let normFreq = max(0.5, min(20.0, centerFreq / 250.0))
            val = (sin(2.0 * .pi * t * normFreq) + 1.0) / 2.0
        }
        return max(0.0, min(1.0, val))
    }
}

// MARK: - PCM Audio Data Loader

final class AudioPCMData: @unchecked Sendable {
    let samples: [Float]
    let sampleRate: Double

    init?(fileURL: URL) {
        guard let file = try? AVAudioFile(forReading: fileURL) else { return nil }
        let format = file.processingFormat
        let frameCount = AVAudioFrameCount(file.length)
        guard frameCount > 0, let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return nil }
        do {
            try file.read(into: buffer)
        } catch {
            return nil
        }
        guard let floatData = buffer.floatChannelData else { return nil }
        let channels = Int(format.channelCount)
        let count = Int(buffer.frameLength)
        if channels == 1 {
            self.samples = Array(UnsafeBufferPointer(start: floatData[0], count: count))
        } else {
            var mono = [Float](repeating: 0, count: count)
            for c in 0..<channels {
                let channelSamples = UnsafeBufferPointer(start: floatData[c], count: count)
                for i in 0..<count {
                    mono[i] += channelSamples[i]
                }
            }
            let scale = 1.0 / Float(channels)
            for i in 0..<count {
                mono[i] *= scale
            }
            self.samples = mono
        }
        self.sampleRate = format.sampleRate
    }
}
