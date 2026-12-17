//
//  iOSSettingsView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

#if os(iOS)

import SwiftUI

struct iOSSettingsView: View {

    @Bindable var vm: ViewModel
    @State private var pendingDelay: Double = 0

    var body: some View {
        Form {
            MSDelaySettingSlider(vm: vm)
        }
        .formStyle(.grouped)
    }
}

private struct MSDelaySettingSlider: View {

    @Bindable var vm: ViewModel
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
                    vm.avManager.msDelay = Int64(pendingDelay)
                }
            }
        }
        .onAppear {
            pendingDelay = Double(vm.avManager.msDelay)
        }
    }
}

#endif
