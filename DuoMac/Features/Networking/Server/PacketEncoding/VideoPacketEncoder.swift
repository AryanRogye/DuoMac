//
//  VideoPacketEncoder.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation
import CoreMedia

enum VideoPacketEncoder {
    public static func encode(
        _ data: Data,
        withFormatDescription formatDescription: CMFormatDescription,
        withTime time: CMTime
    ) -> Data? {

        /// SPS is at index 0
        guard let sps = getParameterSet(formatDescription, index: 0) else {
            return nil
        }
        /// PPS is at index 1
        guard let pps = getParameterSet(formatDescription, index: 1) else {
            return nil
        }

        /// [PacketType] [SPS Size] [SPS] [PPS Size] [PPS] [Time]    [Data]
        ///   1 Byte      4 bytes          4 bytes         24 Bytes  remaining
        var packet = Data()

        packet.append(PacketType.video.rawValue)

        var spsSize = UInt32(sps.count).bigEndian
        var ppsSize = UInt32(pps.count).bigEndian

        withUnsafeBytes(of: &spsSize) {
            packet.append(contentsOf: $0)
        }
        packet.append(sps)

        withUnsafeBytes(of: &ppsSize) {
            packet.append(contentsOf: $0)
        }
        packet.append(pps)
        packet.append(time.toData())
        packet.append(data)

        return packet
    }

    private static func getParameterSet(
        _ format: CMFormatDescription,
        index: Int
    ) -> Data? {
        var pointer: UnsafePointer<UInt8>?
        var size = 0

        let status = CMVideoFormatDescriptionGetH264ParameterSetAtIndex(
            format,
            parameterSetIndex: index,
            parameterSetPointerOut: &pointer,
            parameterSetSizeOut: &size,
            parameterSetCountOut: nil,
            nalUnitHeaderLengthOut: nil
        )

        guard status == noErr, let pointer else {
            return nil
        }

        return Data(bytes: pointer, count: size)
    }

}
