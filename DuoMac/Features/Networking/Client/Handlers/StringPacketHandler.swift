//
//  StringPacketHandler.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation

/// Handles getting the string that the server sends, this follows a strict byte order
/// [String Size] [String]
/// 4 bytes       String Size
enum StringPacketHandler {
    public static func getStringBuffer(from data: inout Data) -> String? {

        /// String Data
        guard let string = data.consumeFourByteLengthAndReturnPayload() else { return nil }

        return String(data: string, encoding: .utf8)
    }
}
