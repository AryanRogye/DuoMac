//
//  TrackpadLeftControls.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/19/26.
//

import SwiftUI

struct TrackpadLeftControls: View {

    @Binding var showKeyboardSettings: Bool
    @Binding var showLatency: Bool
    let keyboardTheme: KeyboardTheme

    var body: some View {
        VStack(spacing: 2) {
            KeyboardButton(theme: keyboardTheme, label: "Keyboard Settings") {
                withAnimation(.spring) {
                    showKeyboardSettings = true
                }
            }
            KeyboardButton(theme: keyboardTheme, label: "\(showLatency ? "Hide" : "View") Latency") {
                withAnimation(.spring) {
                    showLatency.toggle()
                }
            }
        }
    }
}
