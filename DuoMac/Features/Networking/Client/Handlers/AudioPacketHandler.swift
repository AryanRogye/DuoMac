//
//  AudioPacketHandler.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import Foundation
import AVFoundation
import CoreMedia

struct AudioPacketHandlerResult {
    let cookie: Data
    let time: CMTime
    let data: Data
}

/// Handles getting the audio buffer from the data, this follows a strict byte order
/// [Cookie Size] [Cookie]  [Time]    [Audio]
/// 4 bytes    Cookie Size  24 Bytes  Remaining
enum AudioPacketHandler {

    public static func getAudioBuffer(from data: inout Data) -> AudioPacketHandlerResult? {

        guard let cookie = data.consumeFourByteLengthAndReturnPayload() else { return nil }

        guard let time = data.consumeTwentyFourBytePayload()?.dataToCMTime() else { return nil }

        let audioData = data

        return .init(cookie: cookie, time: time, data: audioData)
    }

}
