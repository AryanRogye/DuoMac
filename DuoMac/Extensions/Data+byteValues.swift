//
//  Data+byteValues.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation
import CoreMedia

extension Data {
    public func oneByteValue() -> Int {
        self.prefix(1).withUnsafeBytes {
            Int(UInt8(bigEndian: $0.loadUnaligned(as: UInt8.self)))
        }
    }

    public func fourByteFloat32Value() -> Float32 {
        let bits = self.prefix(4).withUnsafeBytes {
            $0.loadUnaligned(as: UInt32.self)
        }
        return Float32(bitPattern: UInt32(littleEndian: bits))
    }

    public func fourByteIntValue() -> Int {
        return self.prefix(4).withUnsafeBytes {
            Int(UInt32(bigEndian: $0.loadUnaligned(as: UInt32.self)))
        }
    }
}

extension Data.SubSequence {
    public func twentyFourByteCMTime() -> CMTime? {
        guard count >= MemoryLayout<CMTime>.size else { return nil }
        return prefix(24).withUnsafeBytes {
            $0.loadUnaligned(as: CMTime.self)
        }
    }

}
