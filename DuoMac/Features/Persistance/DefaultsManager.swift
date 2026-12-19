//
//  DefaultsManager.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

import Defaults
import Foundation

@Observable
@MainActor
final class DefaultsManager {
    var trackpadMultiplier: CGFloat = Defaults[.trackpadMultiplier] {
        didSet {
            Defaults[.trackpadMultiplier] = trackpadMultiplier
        }
    }
    var msDelay: Int64 = Defaults[.msDelay] {
        didSet {
            Defaults[.msDelay] = msDelay
        }
    }
    var keyHeight: CGFloat = Defaults[.keyHeight] {
        didSet {
            Defaults[.keyHeight] = keyHeight
        }
    }
}
