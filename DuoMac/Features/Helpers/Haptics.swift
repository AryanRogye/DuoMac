//
//  Haptics.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

#if os(iOS)

import UIKit

enum Haptics {
    /// Impact (collisions, button presses, snapping)
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Notification (task outcomes)
    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }

    /// Selection (scrolling wheels, custom pickers, scrubbing)
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }
}

#endif
