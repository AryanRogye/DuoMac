//
//  KeyboardSettings.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/19/26.
//

import SwiftUI

struct KeyboardSettings: View {

    @Bindable var defaultsManager: DefaultsManager
    @Binding var showKeyboardSettings: Bool

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack {
                ZStack {
                    KeyboardSettingsXMark(showKeyboardSettings: $showKeyboardSettings)
                    KeyboardSettingsHeader()
                }

                VStack(alignment: .leading) {
                    HStack(alignment: .center) {
                        Text("Keyboard Height")
                            .foregroundStyle(.white)

                        Spacer()

                        Text("\(defaultsManager.keyHeight, specifier: "%.2f")")
                            .monospacedDigit()
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    Slider(value: $defaultsManager.keyHeight, in: 400...600, step: 1)
                }
                .padding(6)
            }
        }
        .padding(6)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.black)
    }
}

// MARK: - Header
private struct KeyboardSettingsHeader: View {
    var body: some View {
        HStack {
            Spacer()

            Text("Keyboard Settings")
                .font(.system(size: 16))
                .fontWeight(.bold)
                .foregroundStyle(.white)

            Spacer()
        }
    }
}

// MARK: - XMark
private struct KeyboardSettingsXMark: View {

    @Binding var showKeyboardSettings: Bool

    var body: some View {
        HStack {
            Spacer()

            Button {
                withAnimation(.spring) {
                    showKeyboardSettings = false
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16))
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(8)
                    .background(.white.opacity(0.2), in: .rect(cornerRadius: 13))
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    KeyboardSettings(defaultsManager: DefaultsManager(), showKeyboardSettings: .constant(true))
}
