//
//  Data+consumeFourBytesAndReturnFloat32.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

import Foundation

extension Data {
    public mutating func consumeFourBytesAndReturnFloat32() -> Float32? {
        guard self.count >= 4 else { return nil }

        let info = self.fourByteFloat32Value()
        self = self.dropFirst(1)

        return info
    }
}
