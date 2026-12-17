//
//  AudioPacketEncoder.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import Foundation
import AVFoundation
import CoreMedia

enum AudioPacketEncoder {
    public static func encode(
        _ data: Data,
        withMagicCookie cookie: Data,
        withTime time: CMTime
    ) -> Data {

        /// [PacketType] [Cookie Size] [Cookie]  [Time]    [Audio]
        ///   1 Byte     4 bytes    Cookie Size  24 Bytes  Remaining
        var packet = Data()

        packet.append(PacketType.audio.rawValue)

        var cookieSize = UInt32(cookie.count).bigEndian
        withUnsafeBytes(of: &cookieSize) {
            packet.append(contentsOf: $0)
        }

        packet.append(cookie)
        packet.append(time.toData())
        packet.append(data)

        return packet
    }
}
