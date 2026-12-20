//
//  TrackpadMultiplierSlider.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/19/26.
//

import SwiftUI

struct TrackpadMultiplierSlider: View {

    @Bindable var defaultsManager: DefaultsManager

    var body: some View {
        Text("\(defaultsManager.trackpadMultiplier)x")
        Slider(
            value: $defaultsManager.trackpadMultiplier,
            in: 1...10,
            step: 0.1
        )
    }
}
