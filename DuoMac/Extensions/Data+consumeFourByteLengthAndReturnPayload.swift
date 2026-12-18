//
//  Data+consumeFourByteLengthAndReturnPayload.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation

extension Data {
    /// Reads a 4-byte length (N), then consumes and returns
    /// the following N bytes as a single Data subsequence.
    ///
    /// Before:
    /// [ Length: N ][     N-byte payload     ][ Remaining Data ]
    ///    4 bytes    └──────────┬────────────┘
    ///                          ▼
    ///                       Returned
    ///
    /// After:
    /// [ Remaining Data ]
    ///
    /// Total bytes consumed: 4 + N
    ///
    /// Returns nil without modifying self if the length prefix
    /// or the complete payload is unavailable.
    public mutating func consumeFourByteLengthAndReturnPayload() -> Data.SubSequence? {
        /// make sure that we have 4 bytes of size
        guard self.count >= 4 else { return nil }

        /// get the size of the data which is following the bytes
        /// [Data Size]  [Data We Need]
        ///   4 bytes     whatever data size is
        let size = self.fourByteIntValue()

        /// make sure that we have the actual byte size of info
        guard self.count - 4 >= size else { return nil }

        /// get the info
        let info = self.dropFirst(4).prefix(size)

        /// drop the info from the data
        self = self.dropFirst(4 + size)

        return info
    }
}
