//
//  AudioManager.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

#if os(iOS)

import Foundation
import SnapCoreEngine
import AVFoundation

@Observable
@MainActor
final class AudioManager {

    /// Decode Audio
    private let audioDecoder = AudioDecoder()

    /// Plays the audio
    public let audioRenderer = AVSampleBufferAudioRenderer()

    /// `AVSampleBufferDisplayLayer`' receiver
    private var audioReceiver: AVSampleBufferAudioRenderer.Receiver?

    /// Audio Status
    public var status: String = ""

    /// Variable lets us know when the next time to play the audio is
    private var nextAudioPTS: CMTime?

    /// Error Flags
    var error: String?
    var showError: Bool = false

    init() {
        setupAudio()
    }

    public func enqueue(audioData: Data, cookie: Data, time: CMTime) {

        guard let audioReceiver else { return }

        guard let (buffer, nextPTS) = self.audioDecoder.decodeAndGetCMSampleBufferAtTime(
            withCookie: cookie,
            audio: audioData,
            time: self.nextAudioPTS ?? time
        ) else {
            return
        }

        self.nextAudioPTS = nextPTS

        guard let buffer else { return }
        let result = audioReceiver.enqueueImmediately(CMReadySampleBuffer(unsafeBuffer: buffer))

        self.status = "Audio Enqueue Result: \(result) At Time \(nextAudioPTS!.formattedTime)"
    }

    // MARK: - Helpers
    func setupAudio() {
        Task.detached {
            do {
                try AVAudioSession.sharedInstance().setCategory(.playback)
                try AVAudioSession.sharedInstance().setActive(true)
            } catch {
                Task { @MainActor in
                    self.error = error.localizedDescription
                    self.showError = true
                }
            }
        }
    }

    /// Sets the Audio Receiver
    public func set(receiver: AVSampleBufferAudioRenderer.Receiver) {
        self.audioReceiver = receiver
    }

    public func clearFlags() {
        self.nextAudioPTS = nil
        audioReceiver?.flush()
    }
}

#endif
