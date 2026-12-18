//
//  TrackpadEvent.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

import Foundation

enum TrackpadEvent {
    case tap
    /// The second click only. The first click was already emitted as .tap.
    case doubleTap
    case rightClick
    case move(CGPoint)
    case scroll(CGPoint)
    case pinch(CGFloat)
    case dragBegan
    case dragMoved(CGPoint)
    case dragEnded

    var label: String {
        switch self {
        case .tap:
            "Tap"
        case .doubleTap:
            "Double Tap"
        case .rightClick:
            "Right Click"
        case .move(let cGPoint):
            "Move: \(cGPoint)"
        case .scroll(let cGPoint):
            "Scroll: \(cGPoint)"
        case .pinch(let cGFloat):
            "Pinch: \(cGFloat)"
        case .dragBegan:
            "Drag Began"
        case .dragMoved(let cGPoint):
            "Drag Moved: \(cGPoint)"
        case .dragEnded:
            "Drag Ended"
        }
    }
}
