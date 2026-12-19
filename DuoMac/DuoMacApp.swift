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
            #if os(macOS)
            NavigationStack {
                MacOSContentView()
            }
            #elseif os(iOS)
            iOSRootView()
                .ignoresSafeArea(.container)
            #endif
        }
    }
}

#if os(iOS)
struct iOSRootView: UIViewControllerRepresentable {

    func makeUIViewController(context: Context) -> DuoMacHostingController {
        print("Called MakeUIViewController")
        return DuoMacHostingController(
            rootView: AnyView(NavigationStack { IOSContentView() })
        )
    }

    func updateUIViewController(
        _ uiViewController: DuoMacHostingController,
        context: Context
    ) {}
}

private protocol DuoMacRootHosting: AnyObject {}

final class DuoMacHostingController: UIHostingController<AnyView>, DuoMacRootHosting {
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .bottom }
    override var childForScreenEdgesDeferringSystemGestures: UIViewController? { nil }

    override init(rootView: AnyView) {
        super.init(rootView: rootView)
    }

    @MainActor @preconcurrency required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
