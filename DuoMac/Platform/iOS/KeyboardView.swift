//
//  KeyboardView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import SwiftUI

struct KeyboardView: View {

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
                            .frame(width: col.width * scale, height: col.height * scale)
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
                    let arrowHeight = max(0, (462 * scale - spacing) / 2)

                    ForEach(bottomRow, id: \.self) { key in
                        KeyboardKeyView(keyboard: key, keyboardTheme: keyboardTheme) { isHolding in
                            if isHolding {
                                heldKeys.insert(key)
                            } else {
                                heldKeys.remove(key)
                            }
                            onUpdateKeys(heldKeys)
                        }
                        .frame(width: key.width * scale, height: key.height * scale)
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

            }
        }
        .overlay(alignment: .bottomLeading) {
            Text("Held Keys: \(heldKeys.map(\.name).joined(separator: ", "))")
        }
    }
}

struct KeyboardKeyView: View {

    let keyboard: KeyboardKey
    let keyboardTheme: KeyboardTheme
    let didPress: (Bool) -> Void

    @State private var selected: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5)
                .fill(keyboardTheme.keyboardStyle.innerKeyBackground)
                .overlay {
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(
                            keyboardTheme.keyboardStyle.innerKeyStroke,
                            style: .init(lineWidth: 0.5)
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(keyboardTheme.keyboardStyle.outerKeyBackground)
                        .overlay {
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(
                                    keyboardTheme.keyboardStyle.outerKeyStroke,
                                    style: .init(lineWidth: 0.5)
                                )
                        }
                        .padding(selected ? 4 : 2)
                        .overlay(alignment: keyboard.alignment) {
                            if keyboard.useImage {
                                Image(systemName: keyboard.image)
                                    .font(.system(size: 10))
                                    .foregroundStyle(.white)
                                    .rotationEffect(.degrees(keyboard.rotation))
                            } else {
                                Text(keyboard.label)
                                    .font(.system(size: 10))
                                    .foregroundStyle(.white)
                                    .padding(4)
                            }
                        }
                }
        }
            .gesture(gesture)
    }

    var gesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                didPress(true)
                withAnimation(.smooth(duration: 0.2)) {
                    selected = true
                }
            }
            .onEnded { _ in
                didPress(false)
                withAnimation(.smooth(duration: 0.2)) {
                    selected = false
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
