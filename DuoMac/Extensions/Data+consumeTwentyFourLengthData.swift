//
//  Data+consumeTwentyFourLengthData.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import Foundation

extension Data {
    public mutating func consumeTwentyFourLengthData() -> Data.SubSequence? {

        /// make sure we have 24 bytes
        guard self.count >= 24 else { return nil }

        /// grab the data
        let info = self.prefix(24)

        /// drop the 24 bytes
        self = self.dropFirst(24)

        return info
    }
}
