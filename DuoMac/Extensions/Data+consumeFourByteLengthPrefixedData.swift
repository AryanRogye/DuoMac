//
//  Data+consumeFourByteLengthPrefixedData.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation

extension Data {
    public mutating func consumeFourByteLengthPrefixedData() -> Data.SubSequence? {
        /// make sure that we have 4 bytes of size
        guard self.count >= 4 else { return nil }

        /// get the size of the SPS data which is following the bytes
        /// [Data Size]  [Data We Need]
        ///   4 bytes     whatever data size is
        let size = self.fourByteValue()

        /// make sure that we have the actual byte size of info
        guard self.count - 4 >= size else { return nil }

        /// get the info
        let info = self.dropFirst(4).prefix(size)

        /// drop the info from the data
        self = self.dropFirst(4 + size)

        return info
    }
}
