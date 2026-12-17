//
//  Data+consumeOneByteLengthPrefixedData.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation

extension Data {
    public mutating func consumeOneByteLengthPrefixedData() -> [Data.SubSequence] {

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
