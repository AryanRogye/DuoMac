//
//  KeyboardButton.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/18/26.
//

import SwiftUI

struct KeyboardButton: View {

    let theme: KeyboardTheme
    let label: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.8))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
                .background {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(theme.keyboardStyle.innerKeyBackground)
                        .overlay {
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(
                                    theme.keyboardStyle.innerKeyStroke,
                                    style: .init(lineWidth: 0.5)
                                )
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(theme.keyboardStyle.outerKeyBackground)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 5)
                                        .stroke(
                                            theme.keyboardStyle.outerKeyStroke,
                                            style: .init(lineWidth: 0.5)
                                        )
                                }
                        }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(4)
    }
}
