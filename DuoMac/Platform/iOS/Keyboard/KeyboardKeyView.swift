//
//  KeyboardKeyView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import SwiftUI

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
                                    .minimumScaleFactor(0.5)
                                    .lineLimit(1)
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
