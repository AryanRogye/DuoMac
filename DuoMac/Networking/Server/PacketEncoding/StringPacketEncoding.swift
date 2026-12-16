//
//  StringPacketEncoding.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation

enum StringPacketEncoding {
    public static func encode(string: String) -> Data {
        /// [PacketType] [String Size] [String]
        ///   1 Byte      4 bytes        String Size
        var packet = Data()
        packet.append(PacketType.string.rawValue)

        let data = Data(string.utf8)

        var size = UInt32(data.count).bigEndian
        withUnsafeBytes(of: &size) {
            packet.append(contentsOf: $0)
        }
        packet.append(data)

        return packet
    }
}
