//
//  TrackpadEvent.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

import Foundation

enum TrackpadEventType: UInt8 {
    case tap = 0
    case doubleTap = 1
    case rightClick = 2
    case move = 3
    case scroll = 4
    case pinch = 5
    case dragBegan = 6
    case dragMoved = 7
    case dragEnded = 8

    init?(rawValue: Int) {
        switch rawValue {
        case 0: self = .tap
        case 1: self = .doubleTap
        case 2: self = .rightClick
        case 3: self = .move
        case 4: self = .scroll
        case 5: self = .pinch
        case 6: self = .dragBegan
        case 7: self = .dragMoved
        case 8: self = .dragEnded
        default: return nil
        }
    }
}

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

    var name: String {
        switch self {
        case .tap:                  "Tap"
        case .doubleTap:            "Double Tap"
        case .rightClick:           "Right Click"
        case .move(let point):      "Move: \(point)"
        case .scroll(let point):    "Scroll: \(point)"
        case .pinch(let amount):    "Pinch: \(amount)"
        case .dragBegan:            "Drag Began"
        case .dragMoved(let point): "Drag Moved: \(point)"
        case .dragEnded:            "Drag Ended"

        }
    }

    var point: Float32? {
        switch self {
        case .tap:                      nil
        case .doubleTap:                nil
        case .rightClick:               nil
        case .move:                     nil
        case .scroll:                   nil
        case .pinch(let cGFloat):       Float32(cGFloat)
        case .dragBegan:                nil
        case .dragMoved:                nil
        case .dragEnded:                nil
        }
    }

    var position: (x: Float32, y: Float32)? {
        switch self {
        case .tap:                      nil
        case .doubleTap:                nil
        case .rightClick:               nil
        case .move(let cGPoint):        (x: Float32(cGPoint.x), y: Float32(cGPoint.y))
        case .scroll(let cGPoint):      (x: Float32(cGPoint.x), y: Float32(cGPoint.y))
        case .pinch:                    nil
        case .dragBegan:                nil
        case .dragMoved(let cGPoint):   (x: Float32(cGPoint.x), y: Float32(cGPoint.y))
        case .dragEnded:                nil
        }
    }

    var eventType: TrackpadEventType {
        switch self {
        case .tap:          .tap
        case .doubleTap:    .doubleTap
        case .rightClick:   .rightClick
        case .move:         .move
        case .scroll:       .scroll
        case .pinch:        .pinch
        case .dragBegan:    .dragBegan
        case .dragMoved:    .dragMoved
        case .dragEnded:    .dragEnded
        }
    }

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
