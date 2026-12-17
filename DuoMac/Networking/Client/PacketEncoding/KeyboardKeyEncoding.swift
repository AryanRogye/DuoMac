//
//  KeyboardKeyEncoding.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation

enum KeyboardKeyEncoding {
    public static func encode(keys: [KeyboardKey]) -> Data {
        /// [PacketType] [Key count] [Key]     [Key] ....
        ///   1 Byte      1 byte     1 Byte    1 Byte
        var packet = Data()
        packet.append(PacketType.keyboard.rawValue)

        var size = UInt8(keys.count).bigEndian
        withUnsafeBytes(of: &size) {
            packet.append(contentsOf: $0)
        }
        for k in keys {
            packet.append(k.rawValue)
        }

        return packet
    }
}
