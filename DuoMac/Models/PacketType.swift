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
}

enum PacketType: UInt8 {
    case video = 0
    case string = 1

    var label: String {
        switch self {
        case .video:
            "Video"
        case .string:
            "String"
        }
    }

    init?(rawValue: Int) {
        switch rawValue {
        case 0: self = .video
        case 1: self = .string
        default: return nil
        }
    }
}
