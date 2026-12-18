//
//  PacketType.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import CoreMedia

enum ClientPacketType {
    case video(CMReadySampleBuffer<CMSampleBuffer.DynamicContent>, CMTime)
    case audio(Data, Data, CMTime)
    case string(String)
    case keyboard(KeyboardKey)
}

enum PacketType: UInt8 {
    case video = 0
    case audio = 1
    case string = 2
    case keyboard = 3
    case trackpad = 4

    var label: String {
        switch self {
        case .video:
            "Video"
        case .audio:
            "Audio"
        case .string:
            "String"
        case .keyboard:
            "Keyboard"
        case .trackpad:
            "Trackpad"
        }
    }

    init?(rawValue: Int) {
        switch rawValue {
        case 0: self = .video
        case 1: self = .audio
        case 2: self = .string
        case 3: self = .keyboard
        case 4: self = .trackpad
        default: return nil
        }
    }
}
