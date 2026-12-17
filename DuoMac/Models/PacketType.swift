//
//  PacketType.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import CoreMedia

enum ClientPacketType {
    case video(CMReadySampleBuffer<CMSampleBuffer.DynamicContent>)
    case string(String)
    case keyboard(KeyboardKey)
}

enum PacketType: UInt8 {
    case video = 0
    case string = 1
    case keyboard = 2

    var label: String {
        switch self {
        case .video:
            "Video"
        case .string:
            "String"
        case .keyboard:
            "Keyboard"
        }
    }

    init?(rawValue: Int) {
        switch rawValue {
        case 0: self = .video
        case 1: self = .string
        case 2: self = .keyboard
        default: return nil
        }
    }
}
