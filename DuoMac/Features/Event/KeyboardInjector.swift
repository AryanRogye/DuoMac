//
//  KeyboardInjector.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

#if os(macOS)

import CoreGraphics

final class KeyboardInjector {
    private let source = CGEventSource(stateID: .hidSystemState)

    func keyDown(_ keyCode: CGKeyCode, flags: CGEventFlags = []) {
        guard let event = CGEvent(
            keyboardEventSource: source,
            virtualKey: keyCode,
            keyDown: true
        ) else { return }

        event.flags = flags
        event.post(tap: .cghidEventTap)
    }

    func keyUp(_ keyCode: CGKeyCode, flags: CGEventFlags = []) {
        guard let event = CGEvent(
            keyboardEventSource: source,
            virtualKey: keyCode,
            keyDown: false
        ) else { return }

        event.flags = flags
        event.post(tap: .cghidEventTap)
    }
}

#endif
