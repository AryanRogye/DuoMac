//
//  TrackpadEncoding.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

import Foundation

enum TrackpadEncoding {
    public static func encode(trackpad: TrackpadEvent) -> Data {

        /// [Packet Type] [TrackpadEvent] Optional: [X]       [Y]       or Optional: [Float32 amount]
        ///    1 Byte        1 Byte                 4 Bytes   4 Bytes                4 Bytes
        var packet = Data()
        packet.append(PacketType.trackpad.rawValue)
        packet.append(trackpad.eventType.rawValue)

        if let position = trackpad.position {
            var x = position.x
            var y = position.y
            withUnsafeBytes(of: &x) {
                packet.append(contentsOf: $0)
            }
            withUnsafeBytes(of: &y) {
                packet.append(contentsOf: $0)
            }
        }
        if var point = trackpad.point {
            withUnsafeBytes(of: &point) {
                packet.append(contentsOf: $0)
            }
        }

        return packet
    }
}
