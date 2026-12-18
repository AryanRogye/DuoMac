//
//  Data+consumeOneByteAndReturnInt.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

import Foundation

extension Data {

    /// Consumes the first byte and returns its integer value.
    ///
    /// Before:
    /// [ 0x05 ][ Remaining Data ]
    ///    │
    ///    └──> Returned: 5 (Int)
    ///
    /// After:
    /// [ Remaining Data ]
    ///
    /// Returns nil if no bytes are available.
    public mutating func consumeOneByteAndReturnInt() -> Int? {
        guard self.count >= 1 else { return nil }

        let info = self.oneByteValue()
        self = self.dropFirst(1)

        return info
    }

}
