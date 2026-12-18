//
//  KeyboardPacketHandler.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation

/// Handles getting the keys the client sent over
/// [Number Of Keys]  [Key]   [Key] ....
///   1 byte          1 byte  1 byte
enum KeyboardPacketHandler {
    public static func getKeys(from data: inout Data) -> [KeyboardKey] {

        let keys = data.consumeOneByteCountAndReturnByteArray()
        guard !keys.isEmpty else { return [] }

        return keys.compactMap {
            KeyboardKey(rawValue: UInt8($0.oneByteValue()))
        }
    }
}
