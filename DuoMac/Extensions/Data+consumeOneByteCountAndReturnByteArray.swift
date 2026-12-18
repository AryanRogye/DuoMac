//
//  Data+consumeOneByteCountAndReturnByteArray.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation

extension Data {
    /// Reads a 1-byte count (N), then consumes and returns
    /// the following N bytes as individual Data subsequences.
    ///
    /// Before:
    /// [ Count: 3 ][ A ][ B ][ C ][ Remaining Data ]
    ///    1 byte     1     1     1
    ///               └─────┬─────┘
    ///                     ▼
    ///              Returned: [A, B, C]
    ///
    /// After:
    /// [ Remaining Data ]
    ///
    /// Returns an empty array without mutation if insufficient
    /// bytes are available.
    public mutating func consumeOneByteCountAndReturnByteArray() -> [Data.SubSequence] {

        /// make sure that the first count is there
        guard self.count >= 1 else { return [] }

        /// grab the actual count
        let count = self.oneByteValue()

        /// make sure that the count exists + the already consumed start byte
        guard self.count - 1 >= count else { return [] }

        /// drop the first count value
        self = self.dropFirst(1)

        /// end result goes in here
        var infos: [Data.SubSequence] = []

        /// each count we append its byte into infos
        for _ in 0..<count {
            infos.append(self.prefix(1))
            self = self.dropFirst(1)
        }

        return infos
    }
}
