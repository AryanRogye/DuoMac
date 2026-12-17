//
//  CMTime+toData.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import CoreMedia

extension CMTime {
    func toData() -> Data {
        withUnsafeBytes(of: self) { Data($0) }
    }
}
