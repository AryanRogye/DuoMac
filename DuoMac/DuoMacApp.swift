//
//  DuoMacApp.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import SwiftUI

@main
struct DuoMacApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                #if os(macOS)
                MacOSContentView()
                #elseif os(iOS)
                IOSContentView()
                #endif
            }
        }
    }
}
