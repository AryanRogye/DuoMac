//
//  VideoPacketHandler.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation
import CoreMedia
import SnapCoreEngine

/// Handles getting the video buffer from the data this follows a strict byte order
/// [SPS Size]  [SPS Data]       [PPS Size] [PPS Data]        [Data]
/// 4 bytes     SPS Size Bytes   4 bytes    PPS Size Bytes    remaining
enum VideoPacketHandler {

    public static func getVideoBuffer(from data: inout Data) -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent>? {

        /// SPS Data
        guard let sps = data.consumeFourByteLengthPrefixedData() else { return nil }

        /// PPS Data
        guard let pps = data.consumeFourByteLengthPrefixedData() else { return nil }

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
        guard let buffer = try? VideoDecoder.createLiveH264SampleBuffer(h264Data: videoData, formatDescription: format) else {
            return nil
        }

        /// Return a ready sample buffer
        return CMReadySampleBuffer(unsafeBuffer: buffer)
    }
}
