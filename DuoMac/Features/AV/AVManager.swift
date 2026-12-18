//
//  AVManager.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

#if os(iOS)

import Foundation
import CoreMedia
import AVFoundation

@Observable
@MainActor
final class AVManager {

    /// First time we have recieved Video or Audio
    var timeStartAt: CMTime?

    /// Syncs audio and video
    let synchronizer = AVSampleBufferRenderSynchronizer()

    /// Audio Manager
    var audioManager = AudioManager()

    /// Video Manager
    var videoManager = VideoManager()

    /// Ms Delay
    var msDelay: Int64 = 100

    init() {
        /// playback should not start immediately on rate change requests.
        self.synchronizer.delaysRateChangeUntilHasSufficientMediaData = false
        observeMsDelay()
    }

    /// Sets the audios synchronizerRate to 100ms
    func setSynchronizerRate(_ time: CMTime) {
        if self.timeStartAt == nil {
            self.timeStartAt = time

            let hostTime = CMClockGetTime(CMClockGetHostTimeClock())

            let startTime = CMTimeAdd(
                hostTime,
                CMTime(value: msDelay, timescale: 1000)
            )

            synchronizer.setRate(
                1.0,
                time: time,
                atHostTime: startTime
            )
        }
    }

    // MARK: - Observations
    private func observeMsDelay() {
        withObservationTracking {
            _ = msDelay
        } onChange: { [weak self] in
            DispatchQueue.main.async {
                guard let self else { return }

                self.clearFlags()

                self.observeMsDelay()
            }
        }

    }

    // MARK: - Helpers
    public func clearFlags() {
        self.timeStartAt = nil
        self.videoManager.clearFlags()
        self.audioManager.clearFlags()
    }
}

#endif
