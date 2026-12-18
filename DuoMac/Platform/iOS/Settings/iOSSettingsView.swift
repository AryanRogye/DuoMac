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

#endif
