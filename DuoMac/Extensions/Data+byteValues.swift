//
//  Data+byteValues.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation

extension Data {
    public func oneByteValue() -> Int {
        self.prefix(1).withUnsafeBytes {
            Int(UInt8(bigEndian: $0.loadUnaligned(as: UInt8.self)))
        }
    }

    public func fourByteValue() -> Int {
        return self.prefix(4).withUnsafeBytes {
            Int(UInt32(bigEndian: $0.loadUnaligned(as: UInt32.self)))
        }
    }
}
