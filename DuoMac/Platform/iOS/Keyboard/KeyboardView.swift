//
//  KeyboardView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

#if os(iOS)

import SwiftUI

struct KeyboardView: View {

    @Bindable var defaultsManager: DefaultsManager
    let keyboardTheme: KeyboardTheme

    let rows: [[KeyboardKey]] = [
        functionRow,
        numberRow,
        qwertyRow,
        homeRow,
        shiftRow
    ]

    @State private var spacing: CGFloat = 2
    @State private var heldKeys: Set<KeyboardKey> = []
    let onUpdateKeys: (Set<KeyboardKey>) -> Void
    let onEvent: (TrackpadEvent) -> Void

    @State private var showKeyboardSettings = false

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: spacing) {
                ForEach(rows, id: \.self) { row in
                    let scale = scale(
                        for: row,
                        spacing: spacing,
                        availableWidth: geo.size.width
                    )
                    HStack(spacing: spacing) {
                        ForEach(row, id: \.self) { col in
                            KeyboardKeyView(keyboard: col, keyboardTheme: keyboardTheme) { isHolding in
                                if isHolding {
                                    heldKeys.insert(col)
                                } else {
                                    heldKeys.remove(col)
                                }
                                onUpdateKeys(heldKeys)
                            }
                            .frame(width: col.width * scale, height: defaultsManager.keyHeight * scale)
                        }
                    }
                }

                HStack(spacing: spacing) {

                    let scale = scale(
                        for: bottomRow + [.leftArrow, .topArrow, .rightArrow],
                        spacing: spacing,
                        availableWidth: geo.size.width
                    )

                    let arrowWidth = 476 * scale
                    let arrowHeight = max(0, (defaultsManager.keyHeight * scale - spacing) / 2)

                    ForEach(bottomRow, id: \.self) { key in
                        KeyboardKeyView(keyboard: key, keyboardTheme: keyboardTheme) { isHolding in
                            if isHolding {
                                heldKeys.insert(key)
                            } else {
                                heldKeys.remove(key)
                            }
                            onUpdateKeys(heldKeys)
                        }
                        .frame(width: key.width * scale, height: defaultsManager.keyHeight * scale)
                    }

                    /// arrow buttons
                    HStack(alignment: .bottom, spacing: spacing) {
                        KeyboardKeyView(keyboard: .leftArrow, keyboardTheme: keyboardTheme) { isHolding in
                            if isHolding {
                                heldKeys.insert(.leftArrow)
                            } else {
                                heldKeys.remove(.leftArrow)
                            }
                            onUpdateKeys(heldKeys)
                        }
                        .frame(width: arrowWidth, height: arrowHeight)

                        VStack(spacing: spacing) {
                            KeyboardKeyView(keyboard: .topArrow, keyboardTheme: keyboardTheme)  { isHolding in
                                if isHolding {
                                    heldKeys.insert(.topArrow)
                                } else {
                                    heldKeys.remove(.topArrow)
                                }
                                onUpdateKeys(heldKeys)
                            }
                            .frame(width: arrowWidth, height: arrowHeight)

                            KeyboardKeyView(keyboard: .bottomArrow, keyboardTheme: keyboardTheme)  { isHolding in
                                if isHolding {
                                    heldKeys.insert(.bottomArrow)
                                } else {
                                    heldKeys.remove(.bottomArrow)
                                }
                                onUpdateKeys(heldKeys)
                            }
                            .frame(width: arrowWidth, height: arrowHeight)
                        }

                        KeyboardKeyView(keyboard: .rightArrow, keyboardTheme: keyboardTheme) { isHolding in
                            if isHolding {
                                heldKeys.insert(.rightArrow)
                            } else {
                                heldKeys.remove(.rightArrow)
                            }
                            onUpdateKeys(heldKeys)
                        }
                        .frame(width: arrowWidth, height: arrowHeight)
                    }
                }
                if showKeyboardSettings {
                    HStack {
                        Spacer()

                        Button {
                            withAnimation(.spring) {
                                showKeyboardSettings = false
                            }
                        } label: {
                            Image(systemName: "xmark")
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .background(.black)
                    .transition(.move(edge: .bottom))
                } else {
                    HStack(spacing: 0) {
                        VStack {
                            KeyboardButton(theme: keyboardTheme, label: "Keyboard Settings") {
                                withAnimation(.spring) {
                                    showKeyboardSettings = true
                                }
                            }
                        }
                        .frame(width: (geo.size.width / 2) / 2)
                        .frame(maxHeight: .infinity, alignment: .top)

                        TrackpadView(keyboardTheme: keyboardTheme, onEvent: onEvent)
                            .frame(width: geo.size.width / 2)
                            .frame(maxHeight: .infinity)

                        VStack {
                            Button{
                                withAnimation(.spring) {
                                    showKeyboardSettings = true
                                }
                            } label: {
                                Text("HERE")
                            }
                        }
                        .frame(width: (geo.size.width / 2) / 2)
                        .frame(maxHeight: .infinity, alignment: .top)
                    }
                    .transition(.move(edge: .bottom))
                }
            }
        }
    }
}

private func scale(for keys: [KeyboardKey], spacing: CGFloat, availableWidth: CGFloat) -> CGFloat {
    let totalKeyWidth = keys.reduce(0) { $0 + $1.width }
    let totalSpacing = spacing * CGFloat(keys.count - 1)

    guard availableWidth.isFinite, totalKeyWidth > 0 else { return 0 }
    return max(0, availableWidth - totalSpacing) / totalKeyWidth
}

#Preview {
    ZStack {
        KeyboardBackgroundView(keyboardTheme: .defaultTheme)
        KeyboardView(defaultsManager: DefaultsManager(), keyboardTheme: .defaultTheme, onUpdateKeys: { _ in }, onEvent: { _ in })
    }
}

#endif
