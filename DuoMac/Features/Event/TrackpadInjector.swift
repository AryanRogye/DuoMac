//
//  TrackpadInjector.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

#if os(macOS)
import CoreGraphics
import Foundation
import AppKit

final class TrackpadInjector {
    private let source = CGEventSource(stateID: .hidSystemState)
    private var dragPosition: CGPoint?

    func beginDrag(onScreen screen: NSRect) {
        guard dragPosition == nil else { return }
        let mouse = mousePositionOnScreenCenteringIfNotOnScreen(screen: screen)
        postDrag(.leftMouseDown, at: toCGCoordinates(mouse))
    }

    func drag(delta: CGPoint) {
        guard let position = dragPosition else { return }
        postDrag(.leftMouseDragged, at: CGPoint(x: position.x + delta.x, y: position.y + delta.y))
    }

    func endDrag() {
        guard let position = dragPosition else { return }
        postDrag(.leftMouseUp, at: position)
    }

    private func postDrag(_ type: CGEventType, at position: CGPoint) {
        guard let event = CGEvent(mouseEventSource: source, mouseType: type,
                                  mouseCursorPosition: position, mouseButton: .left) else { return }
        event.setIntegerValueField(.mouseEventClickState, value: 1)
        event.post(tap: .cghidEventTap)
        dragPosition = type == .leftMouseUp ? nil : position
    }

    func tap(onScreen screen: NSRect, count: Int64) {

        let mouse = mousePositionOnScreenCenteringIfNotOnScreen(screen: screen)
        let position = toCGCoordinates(mouse)

        guard let down = CGEvent(
            mouseEventSource: source,
            mouseType: .leftMouseDown,
            mouseCursorPosition: position,
            mouseButton: .left
        ), let up = CGEvent(
            mouseEventSource: source,
            mouseType: .leftMouseUp,
            mouseCursorPosition: position,
            mouseButton: .left
        ) else { return }

        down.setIntegerValueField(.mouseEventClickState, value: count)
        up.setIntegerValueField(.mouseEventClickState, value: count)

        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
    }

    func rightClick(onScreen screen: NSRect) {
        let mouse = mousePositionOnScreenCenteringIfNotOnScreen(screen: screen)
        let position = toCGCoordinates(mouse)

        guard let down = CGEvent(
            mouseEventSource: source,
            mouseType: .rightMouseDown,
            mouseCursorPosition: position,
            mouseButton: .right
        ), let up = CGEvent(
            mouseEventSource: source,
            mouseType: .rightMouseUp,
            mouseCursorPosition: position,
            mouseButton: .right
        ) else { return }

        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
    }

    func scroll(delta: CGPoint, onScreen screen: NSRect) {
        let mouse = mousePositionOnScreenCenteringIfNotOnScreen(
            screen: screen
        )

        guard let event = CGEvent(
            scrollWheelEvent2Source: source,
            units: .pixel,
            wheelCount: 2,
            wheel1: Int32(delta.y),
            wheel2: Int32(delta.x),
            wheel3: 0
        ) else { return }

        event.location = toCGCoordinates(mouse)
        event.post(tap: .cghidEventTap)
    }

    func move(delta: CGPoint, onScreen screen: NSRect) {

        let mouse = mousePositionOnScreenCenteringIfNotOnScreen(screen: screen)

        let next = CGPoint(
            x: mouse.x + delta.x,
            y: mouse.y - delta.y
        )

        guard let event = CGEvent(
            mouseEventSource: source,
            mouseType: .mouseMoved,
            mouseCursorPosition: toCGCoordinates(next),
            mouseButton: .left
        ) else { return }

        event.post(tap: .cghidEventTap)
    }

    // MARK: - Helpers
    private func mousePositionOnScreenCenteringIfNotOnScreen(screen: NSRect) -> CGPoint {
        let mouse = NSEvent.mouseLocation

        if screen.contains(mouse) {
            return mouse
        }

        let center = CGPoint(x: screen.midX, y: screen.midY)
        guard let event = CGEvent(
            mouseEventSource: source,
            mouseType: .mouseMoved,
            mouseCursorPosition: toCGCoordinates(center),
            mouseButton: .left
        ) else {
            return center
        }

        event.post(tap: .cghidEventTap)
        return center
    }

    private func toCGCoordinates(_ point: CGPoint) -> CGPoint {
        let height = NSScreen.screens[0].frame.height

        return CGPoint(
            x: point.x,
            y: height - point.y
        )
    }
}

#endif
