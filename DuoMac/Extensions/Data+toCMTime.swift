//
//  Data+toCMTime.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import Foundation
import CoreMedia

extension Data {
    func dataToCMTime() -> CMTime? {
        guard self.count == MemoryLayout<CMTime>.size else { return nil }
        return self.withUnsafeBytes { $0.loadUnaligned(as: CMTime.self) }
    }
}
