//
//  TrackpadView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

#if os(iOS)

import SwiftUI
import UIKit.UIGestureRecognizerSubclass

struct TrackpadView: View {

    let keyboardTheme: KeyboardTheme
    let onEvent: (TrackpadEvent) -> Void

    var body: some View {
        TrackpadGestureView(onEvent: onEvent)
    }
}

struct TrackpadGestureView: UIViewRepresentable {
    let onEvent: (TrackpadEvent) -> Void

    func makeUIView(context: Context) -> UIView {
        let view = UIView()

        view.backgroundColor = .yellow
        context.coordinator.setupGestures(on: view)

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {
        coordinator.endDrag()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onEvent: onEvent)
    }

    private final class CursorPan: UIPanGestureRecognizer {
        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            super.touchesBegan(touches, with: event)
            // Keep a two-finger tap from becoming a move as one finger lifts.
            if state == .possible, numberOfTouches > 1 {
                state = .failed
            }
        }
    }

    private final class ClickTap: UITapGestureRecognizer {
        private(set) var tapCount = 1

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
            tapCount = touches.first?.tapCount ?? 1
            super.touchesEnded(touches, with: event)
        }
    }

    final class Coordinator {
        private var dragLocation: CGPoint?

        let onEvent: (TrackpadEvent) -> Void

        init(onEvent: @escaping (TrackpadEvent) -> Void) {
            self.onEvent = onEvent
        }

        func setupGestures(on view: UIView) {
            setupRightClick(on: view)
            setupMoveGestures(on: view)
            setupScrollGestures(on: view)
            setupTapGestures(on: view)

            let drag = UILongPressGestureRecognizer(target: self, action: #selector(handleDrag))
            drag.minimumPressDuration = 0.35
            view.addGestureRecognizer(drag)
        }

        @objc private func handleDrag(_ gesture: UILongPressGestureRecognizer) {
            switch gesture.state {
            case .began:
                dragLocation = gesture.location(in: gesture.view)
                onEvent(.dragBegan)
                Haptics.impact(.medium)
            case .changed:
                guard let previous = dragLocation else { return }
                let point = gesture.location(in: gesture.view)
                dragLocation = point
                onEvent(.dragMoved(CGPoint(x: point.x - previous.x, y: point.y - previous.y)))
            case .ended, .cancelled, .failed:
                endDrag()
            default:
                break
            }
        }

        func endDrag() {
            guard dragLocation != nil else { return }
            dragLocation = nil
            onEvent(.dragEnded)
        }

        func setupMoveGestures(on view: UIView) {
            let move = CursorPan(
                target: self,
                action: #selector(handleMove)
            )
            move.minimumNumberOfTouches = 1
            move.maximumNumberOfTouches = 1
            view.addGestureRecognizer(move)
        }

        @objc
        private func handleMove(_ gesture: UIPanGestureRecognizer) {
            let delta = gesture.translation(in: gesture.view)
            gesture.setTranslation(.zero, in: gesture.view)

            onEvent(.move(delta))
        }

        func setupScrollGestures(on view: UIView) {
            let scroll = UIPanGestureRecognizer(
                target: self,
                action: #selector(handleScroll)
            )

            scroll.minimumNumberOfTouches = 2
            scroll.maximumNumberOfTouches = 2

            view.addGestureRecognizer(scroll)
        }

        @objc
        private func handleScroll(_ gesture: UIPanGestureRecognizer) {
            let delta = gesture.translation(in: gesture.view)
            gesture.setTranslation(.zero, in: gesture.view)

            onEvent(.scroll(delta))
        }

        func setupTapGestures(on view: UIView) {
            let tap = ClickTap(
                target: self,
                action: #selector(handleTap)
            )
            view.addGestureRecognizer(tap)
        }

        @objc
        private func handleTap(_ gesture: ClickTap) {
            let secondClick = gesture.tapCount == 2
            onEvent(secondClick ? .doubleTap : .tap)
            Haptics.impact(secondClick ? .medium : .light)
        }

        func setupRightClick(on view: UIView) {
            let rightClick = UITapGestureRecognizer(
                target: self,
                action: #selector(handleRightClick)
            )

            rightClick.numberOfTouchesRequired = 2
            view.addGestureRecognizer(rightClick)
        }

        @objc
        private func handleRightClick(_ gesture: UITapGestureRecognizer) {
            onEvent(.rightClick)
            Haptics.impact(.rigid)
        }
    }
}

//struct TrackpadGesture: UIGestureRecognizerRepresentable {
//
//    func makeUIGestureRecognizer(
//        context: Context
//    ) -> TrackpadGestureRecognizer {
//        let gesture = TrackpadGestureRecognizer()
//        gesture.onEvent = { event in
//            print("Event: \(event.label)")
//        }
//        return gesture
//    }
//
//    func handleUIGestureRecognizerAction(
//        _ recognizer: TrackpadGestureRecognizer,
//        context: Context
//    ) {
//        print("Fingers:", recognizer.numberOfTouches)
//    }
//
//    func updateUIGestureRecognizer(_ recognizer: TrackpadGestureRecognizer, context: Context) {}
//
//    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
//        Coordinator()
//    }
//
//    class Coordinator: NSObject, UIGestureRecognizerDelegate {
//
//        func gestureRecognizer(
//            _ gestureRecognizer: UIGestureRecognizer,
//            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
//        ) -> Bool {
//            true
//        }
//
//        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
//
//        }
//    }
//}

//final class TrackpadGestureRecognizer: UIGestureRecognizer {
//
//    var onEvent: ((TrackpadEvent) -> Void)?
//
//    /// Location of a one click
//    var oneClickMovePosition: CGPoint?
//
//    /// Location of a two click
//    var twoClickMovePosition: CGPoint?
//
//    var lastOneClickLift: Date = .now
//    var shouldPrepareDoubleTap: Bool = false
//
//    override func touchesBegan(
//        _ touches: Set<UITouch>,
//        with event: UIEvent
//    ) {
//
//        print("Callback count:", touches.count)
//        print("Total count:", numberOfTouches)
//
//        /// this means that most likely we're getting ready for a tap or double click or move
//        if touches.count == 1, let first = touches.first {
//            let location = first.location(in: view)
//            oneClickMovePosition = location
//            return
//        }
//
//        /// this means we pressed down with 2 fingers, we're getting ready for a right click or a scroll
//        if touches.count == 2, let first = touches.first {
//            let location = first.location(in: view)
//            twoClickMovePosition = location
//            oneClickMovePosition = nil
//            return
//        }
//
//        /// if we reach this point, even if oneClickMovePosition or twoClickMovePosition was set we can clear it for some other gesture
//        oneClickMovePosition = nil
//        twoClickMovePosition = nil
//
////        for touch in touches {
////            print("Finger Down:", ObjectIdentifier(touch))
////            print("Position:", touch.location(in: view))
////            print("Timestamp:", touch.timestamp)
////        }
////
//    }
//
//    override func touchesMoved(
//        _ touches: Set<UITouch>,
//        with event: UIEvent
//    ) {
//        if touches.count == 1, let first = touches.first, let oneClickMovePosition {
//
//            let location = first.location(in: view)
//
//            /// this is a move
//            if !location.isWithin(range: 5, of: oneClickMovePosition) {
//                self.onEvent?(.move(.zero))
//            }
//        }
//        if touches.count == 2, let first = touches.first, let twoClickMovePosition {
//
//            let location = first.location(in: view)
//
//            /// this is a scroll
//            if !location.isWithin(range: 5, of: twoClickMovePosition) {
//                self.onEvent?(.scroll(.zero))
//            }
//        }
//    }
//
//    override func touchesEnded(
//        _ touches: Set<UITouch>,
//        with event: UIEvent
//    ) {
//        if touches.count == 1, let first = touches.first, let oneClickMovePosition {
//            let location = first.location(in: view)
//
//            if location.isWithin(range: 5, of: oneClickMovePosition) {
//                if abs(lastOneClickLift.timeIntervalSinceNow) <= 0.2, shouldPrepareDoubleTap {
//                    self.onEvent?(.doubleTap)
//                    self.shouldPrepareDoubleTap = false
//                } else {
//                    /// consider this a tap
//                    self.onEvent?(.tap)
//                    shouldPrepareDoubleTap = true
//                }
//            }
//
//            self.lastOneClickLift = .now
//            self.oneClickMovePosition = nil
//            return
//        }
//
//        if touches.count == 2, let first = touches.first, let twoClickMovePosition {
//            let location = first.location(in: view)
//
//            if location.isWithin(range: 5, of: twoClickMovePosition) {
//                self.onEvent?(.rightClick)
//            }
//
//            self.twoClickMovePosition = nil
//            return
//        }
//
////        for touch in touches {
////            print("Finger Up:", ObjectIdentifier(touch))
////            print("Timestamp:", touch.timestamp)
////        }
//    }
//
//    override func touchesCancelled(
//        _ touches: Set<UITouch>,
//        with event: UIEvent
//    ) {
//        state = .cancelled
//    }
//}

#endif
