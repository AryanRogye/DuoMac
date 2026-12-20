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

    @Bindable var defaultsManager: DefaultsManager
    let keyboardTheme: KeyboardTheme
    let onEvent: (TrackpadEvent) -> Void

    var body: some View {
        TrackpadGestureView(
            defaultsManager: defaultsManager,
            onEvent: onEvent
        )
    }
}

struct TrackpadGestureView: UIViewRepresentable {
    let defaultsManager: DefaultsManager
    let onEvent: (TrackpadEvent) -> Void

    func makeUIView(context: Context) -> UIView {
        let view = UIView()

        view.backgroundColor = .yellow
        context.coordinator.setupGestures(on: view)

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.trackpadMultiplier = defaultsManager.trackpadMultiplier
    }

    static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {
        coordinator.endDrag()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(
            trackpadMultiplier: defaultsManager.trackpadMultiplier,
            onEvent: onEvent
        )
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

        public var trackpadMultiplier: CGFloat
        private var dragLocation: CGPoint?

        let onEvent: (TrackpadEvent) -> Void

        init(trackpadMultiplier: CGFloat, onEvent: @escaping (TrackpadEvent) -> Void) {
            self.trackpadMultiplier = trackpadMultiplier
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
            let multiplier = CGFloat(trackpadMultiplier)
            let delta = gesture.translation(in: gesture.view)

            gesture.setTranslation(.zero, in: gesture.view)

            let adjusted = CGPoint(
                x: delta.x * multiplier,
                y: delta.y * multiplier
            )

            onEvent(.move(adjusted))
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

#endif
