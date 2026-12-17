//
//  KeyboardBackgroundView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import SwiftUI

struct KeyboardBackgroundView: View {

    let keyboardTheme: KeyboardTheme

    var body: some View {
        Rectangle()
            .fill(keyboardTheme.keyboardStyle.backgroundColor)
    }
}
