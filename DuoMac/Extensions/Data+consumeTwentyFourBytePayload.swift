//
//  Data+consumeTwentyFourBytePayload.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import Foundation

extension Data {

    /// Consumes and returns the first 24 bytes of Data.
    ///
    /// Before:
    /// [     24-byte payload     ][ Remaining Data ]
    ///  └──────────┬─────────────┘
    ///             ▼
    ///          Returned
    ///
    /// After:
    /// [ Remaining Data ]
    ///
    /// Returns nil if fewer than 24 bytes are available.
    public mutating func consumeTwentyFourBytePayload() -> Data.SubSequence? {

        /// make sure we have 24 bytes
        guard self.count >= 24 else { return nil }

        /// grab the data
        let info = self.prefix(24)

        /// drop the 24 bytes
        self = self.dropFirst(24)

        return info
    }
}
