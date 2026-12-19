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
import Defaults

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
    var msDelay: Int64 = Defaults[.msDelay]

    public static let msDelayDidChange = Notification.Name("AVManager.msDelayDidChange")
    private var msDelayObserver : NSObjectProtocol?

    init() {
        /// playback should not start immediately on rate change requests.
        self.synchronizer.delaysRateChangeUntilHasSufficientMediaData = false
        attachAllObservers()
    }

    @MainActor
    deinit {
        func remove(_ observer: NSObjectProtocol) {
            NotificationCenter.default.removeObserver(observer)
        }

        if let msDelayObserver { remove(msDelayObserver) }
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

    // MARK: - Helpers
    public func clearFlags() {
        self.timeStartAt = nil
        self.videoManager.clearFlags()
        self.audioManager.clearFlags()
    }
}

extension AVManager {

    // MARK: - Observations
    private func attachAllObservers() {
        if msDelayObserver == nil { observeMsDelay() }
    }

    private func observeMsDelay() {
        msDelayObserver = NotificationCenter.default.addObserver(
            forName: Self.msDelayDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.msDelay = Defaults[.msDelay]
                self.clearFlags()
            }
        }
    }

}

#endif
