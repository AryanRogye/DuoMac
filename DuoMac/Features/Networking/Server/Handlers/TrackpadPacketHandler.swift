//
//  TrackpadPacketHandler.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

import Foundation

enum TrackpadPacketHandler {


    /// [TrackpadEvent] Optional: [X]       [Y]       or Optional: [Float32 amount]
    /// 1 Byte                    4 Bytes   4 Bytes                4 Bytes
    public static func getTrackpad(from data: inout Data) -> TrackpadEvent? {

        /// Raw Value of Int
        guard let trackpadEventRawValue = data.consumeOneByteAndReturnInt() else {
            return nil
        }

        /// Event Type For Trackpad
        guard let eventType = TrackpadEventType.init(rawValue: trackpadEventRawValue) else {
            return nil
        }

        switch eventType {
        case .tap:
            return .tap
        case .doubleTap:
            return .doubleTap
        case .rightClick:
            return .rightClick
        case .move:
            guard let x = data.consumeFourBytesAndReturnFloat32() else { return nil }
            guard let y = data.consumeFourBytesAndReturnFloat32() else{ return nil }
            return .move(.init(x: CGFloat(x), y: CGFloat(y)))
        case .scroll:
            guard let x = data.consumeFourBytesAndReturnFloat32() else { return nil }
            guard let y = data.consumeFourBytesAndReturnFloat32() else{ return nil }
            return .scroll(.init(x: CGFloat(x), y: CGFloat(y)))
        case .dragMoved:
            guard let x = data.consumeFourBytesAndReturnFloat32() else { return nil }
            guard let y = data.consumeFourBytesAndReturnFloat32() else{ return nil }
            return .dragMoved(.init(x: CGFloat(x), y: CGFloat(y)))
        case .pinch:
            guard let amount = data.consumeFourBytesAndReturnFloat32() else { return nil }
            return .pinch(CGFloat(amount))
        case .dragBegan:
            return .dragBegan
        case .dragEnded:
            return .dragEnded
        }
    }
}
