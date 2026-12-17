//
//  VideoManager.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import Foundation
import CoreMedia
import AVFoundation

@Observable
@MainActor
final class VideoManager {

    /// What plays the video
    private var videoReceiver: AVSampleBufferVideoRenderer.Receiver?

    /// Video Status
    public var status: String = ""

    /// Sets the Video Receiver
    public func set(receiver: AVSampleBufferVideoRenderer.Receiver) {
        self.videoReceiver = receiver
    }

    /// Enqueue's buffer onto the video receiver
    public func enqueue(buffer: CMReadySampleBuffer<CMSampleBuffer.DynamicContent>, time: CMTime) {
        guard let videoReceiver else { return }
        let result = videoReceiver.enqueueImmediately(buffer)

        self.status = "Video Enqueue: \(result) At Time: \(time.formattedTime)"
    }

    public func clearFlags() {
        Task {
            await videoReceiver?.flush(removingDisplayedImage: true)
        }
    }
}
