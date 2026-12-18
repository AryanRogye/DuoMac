//
//  VideoPacketHandler.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation
import CoreMedia
import SnapCoreEngine

struct VideoPacketHandlerResult {
    let buffer: CMReadySampleBuffer<CMSampleBuffer.DynamicContent>
    let time: CMTime
}

/// Handles getting the video buffer from the data this follows a strict byte order
/// [SPS Size]  [SPS Data]       [PPS Size] [PPS Data]        [CMTime]    [Data]
/// 4 bytes     SPS Size Bytes   4 bytes    PPS Size Bytes     24 Bytes   remaining
enum VideoPacketHandler {

    public static func getVideoBuffer(from data: inout Data) -> VideoPacketHandlerResult? {

        /// SPS Data
        guard let sps = data.consumeFourByteLengthAndReturnPayload() else { return nil }

        /// PPS Data
        guard let pps = data.consumeFourByteLengthAndReturnPayload() else { return nil }

        /// CMTime
        guard let time = data.consumeTwentyFourBytePayload()?.dataToCMTime() else { return nil }

        /// (Rest)
        let videoData = data

        /// Make sure Data isnt empty
        guard !sps.isEmpty, !pps.isEmpty, !videoData.isEmpty else {
            return nil
        }

        /// Get the `CMFormatDescription` from SPS and PPS
        guard let format = VideoDecoder.getFormatDescription(sps: sps, pps: pps) else {
            return nil
        }

        /// Create the buffer
        guard let buffer = try? VideoDecoder.createLiveH264SampleBuffer(
            h264Data: videoData,
            formatDescription: format,
            displayImmediately: false,
            withTime: time
        ) else {
            return nil
        }

        /// Return a ready sample buffer and time
        return .init(
            buffer: CMReadySampleBuffer(unsafeBuffer: buffer),
            time: time
        )
    }
}
