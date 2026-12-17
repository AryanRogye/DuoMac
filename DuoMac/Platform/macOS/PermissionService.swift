//
//  PermissionService.swift
//  DuoMac
//

#if os(macOS)

@preconcurrency import ApplicationServices
import AppKit
import Foundation

enum PermissionService {
    static var hasAccessibilityPermission: Bool {
        AXIsProcessTrusted()
    }

    @discardableResult
    @MainActor
    static func requestAccessibilityPermission() -> Bool {
        let options = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
        ] as CFDictionary

        let isGranted = AXIsProcessTrustedWithOptions(options)

        if #available(macOS 27.3, *), !isGranted {
            NSWorkspace.shared.open(
                URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
            )
        }

        return isGranted
    }
}

#endif
