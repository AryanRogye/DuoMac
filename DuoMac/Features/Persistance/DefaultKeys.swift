//
//  DefaultKeys.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

import Defaults
import Foundation

extension Defaults.Keys {
    static let trackpadMultiplier: Key<CGFloat> = .init("trackpadMultiplier", default: 1.0)
    static let msDelay: Key<Int64> = .init("MSDelay", default: 100)
    static let keyHeight: Key<CGFloat> = .init("KeyHeight", default: 476)
}
