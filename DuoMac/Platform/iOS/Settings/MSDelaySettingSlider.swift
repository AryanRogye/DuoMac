//
//  MSDelaySettingSlider.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

#if os(iOS)

import SwiftUI

struct MSDelaySettingSlider: View {

    @Bindable var defaultsManager: DefaultsManager
    @State private var pendingDelay: Double = 0

    var body: some View {
        Section("MS Delay For Audio/Video") {
            Text("\(Int(pendingDelay)) ms")
            Slider(
                value: $pendingDelay,
                in: 0...1000,
                step: 10
            ) { isEditing in
                if !isEditing {
                    defaultsManager.msDelay = Int64(pendingDelay)
                    postDidChange()
                }
            }
        }
        .onAppear {
            pendingDelay = Double(defaultsManager.msDelay)
        }
    }

    private func postDidChange() {
        NotificationCenter.default.post(
            name: AVManager.msDelayDidChange,
            object: self
        )
    }
}

#endif
