//
//  IOSContentView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

#if os(iOS)

import SwiftUI
import CoreMedia
import AVFoundation
import SnapCoreEngine

enum DuoLayout {
    case none
    case closedPortrait
    case closedLandscape
    case openLandscape
    case openPortrait

    var label: String {
        switch self {
        case .none:
            "None"
        case .closedPortrait:
            "Closed Portrait"
        case .closedLandscape:
            "Closed Landscape"
        case .openLandscape:
            "Open Landscape"
        case .openPortrait:
            "Open Portrait"
        }
    }

    func leadingOffset(for size: GeometryProxy) -> CGFloat {
        switch self {
        case .closedLandscape, .closedPortrait:
            return 0
        default:
            return -size.safeAreaInsets.leading
        }
    }

    func topOffset(for size: GeometryProxy) -> CGFloat {
        return -size.safeAreaInsets.top
    }

    func topKeyboardOffset(for size: GeometryProxy, regions: [ReservedRegion]) -> CGFloat {
        return height(for: size, regions: regions) + topOffset(for: size)
    }

    func topKeyboardContentOffset(for size: GeometryProxy, regions: [ReservedRegion]) -> CGFloat {
        if let division = regions.first {
            return height(for: size, regions: regions) + topOffset(for: size) + (division.frame.height / 2)
        } else {
            return height(for: size, regions: regions) + topOffset(for: size)
        }
    }

    func width(for size: GeometryProxy) -> CGFloat {
        switch self {
        case .closedLandscape, .closedPortrait:
            return size.size.width
        default:
            return size.size.width + size.safeAreaInsets.leading + size.safeAreaInsets.trailing
        }
    }

    func height(for size: GeometryProxy, regions: [ReservedRegion]) -> CGFloat {
        if let division = regions.first, self == .openPortrait {
            return division.frame.minY + (division.frame.height / 2) + size.safeAreaInsets.top
        }
        else if self == .openPortrait {
            return (size.size.height + size.safeAreaInsets.top + size.safeAreaInsets.bottom) / 2
        }
        else {
            return size.size.height + size.safeAreaInsets.top + size.safeAreaInsets.bottom
        }
    }

    func keyboardContentLeadingOffset(for size: GeometryProxy) -> CGFloat {
        return 5
    }

    func keyboardContentWidth(for size: GeometryProxy) -> CGFloat {
        max(0, width(for: size) - 10)
    }

    func keyboardHeight(for size: GeometryProxy, regions: [ReservedRegion]) -> CGFloat {
        let total = size.size.height + size.safeAreaInsets.top + size.safeAreaInsets.bottom
        return total - height(for: size, regions: regions)
    }

    func keyboardContentHeight(for size: GeometryProxy, regions: [ReservedRegion]) -> CGFloat {
        if let division = regions.first, self == .openPortrait {
            let keyboard = keyboardHeight(for: size, regions: regions)
            return keyboard - (division.frame.height / 2)
        }
        return 0
    }

    init(
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass?,
        isLandscape: Bool
    ) {
        guard let horizontalSizeClass, let verticalSizeClass else {
            self = .none
            return
        }

        if horizontalSizeClass == .compact, verticalSizeClass == .regular, !isLandscape {
            self = .closedPortrait
            return
        }
        else if horizontalSizeClass == .compact, verticalSizeClass == .compact, isLandscape {
            self = .closedLandscape
            return
        }
        else if horizontalSizeClass == .regular, verticalSizeClass == .regular, isLandscape {
            self = .openLandscape
            return
        }
        else if horizontalSizeClass == .regular, verticalSizeClass == .regular, !isLandscape {
            self = .openPortrait
            return
        }

        self = .none
    }
}

struct IOSContentView: View {

    @State private var vm = ViewModel()

    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    @State private var isLandscape = false
    @State private var keyboardTheme: KeyboardTheme = .defaultTheme

    private var duoLayout: DuoLayout {
        .init(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            isLandscape: isLandscape
        )
    }

    var body: some View {
        VStack {
            GeometryReader { geo in
                let regions = geo.reservedRegions(kind: .division)
                ZStack {
                    VideoDisplayView { receiver in
                        vm.receiver = receiver
                    }

                    if !vm.isConnected {
                        VStack {
                            Text("Not Connected To Server")
                                .foregroundStyle(.gray.opacity(0.5))
                                .font(.body)
                                .fontWeight(.semibold)

                            if let serverError = vm.serverError {
                                Text(serverError)
                                    .foregroundStyle(.gray.opacity(0.4))
                                    .font(.callout)
                                    .fontWeight(.semibold)
                            }
                        }
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    }
                }
                .frame(
                    width: duoLayout.width(for: geo),
                    height: duoLayout.height(for: geo, regions: regions)
                )
                .offset(
                    x: duoLayout.leadingOffset(for: geo),
                    y: duoLayout.topOffset(for: geo)
                )

                if duoLayout == .openPortrait {
                    KeyboardBackgroundView(keyboardTheme: keyboardTheme)
                        .frame(
                            width: duoLayout.width(for: geo),
                            height: duoLayout.keyboardHeight(for: geo, regions: regions)
                        )
                        .offset(
                            x: duoLayout.leadingOffset(for: geo),
                            y: duoLayout.topKeyboardOffset(for: geo, regions: regions)
                        )

                    KeyboardView(keyboardTheme: keyboardTheme, onUpdateKeys: vm.sendKeyboardToServer)
                        .frame(
                            width: duoLayout.keyboardContentWidth(for: geo),
                            height: duoLayout.keyboardContentHeight(for: geo, regions: regions)
                        )
                        .offset(
                            x: duoLayout.keyboardContentLeadingOffset(for: geo),
                            y: duoLayout.topKeyboardContentOffset(for: geo, regions: regions)
                        )
                }
            }
        }
        .onGeometryChange(for: Bool.self) { geometry in
            geometry.size.width > geometry.size.height
        } action: { isLandscape in
            self.isLandscape = isLandscape
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    if vm.isConnected {
                        vm.disconnect()
                    } else {
                        vm.connect()
                    }
                } label: {
                    Image(systemName: "externaldrive.connected.to.line.below")
                }
            }
        }
    }
}

@Observable
@MainActor
final class ViewModel {

    let client = WebSocketClient()
    var status: String = ""
    var stringStatus: String = ""

    var receiver: AVSampleBufferVideoRenderer.Receiver?

    var serverError: String? = nil

    var isConnected: Bool {
        client.isConnected
    }

    init() {
        self.client.onDisconnect = { disconnectStatus in
            self.serverError = disconnectStatus
            self.disconnect()
        }
        self.client.onMessage = { info in
            guard let receiver = self.receiver else { return }
            guard let type = info else { return }

            switch type {
            case .video(let buffer):
                let result = receiver.enqueueImmediately(buffer)
                self.status = "Enqueue Result: \(result)"
            case .string(let string):
                self.stringStatus = "Test String: \(string)"
            case .keyboard:
                return
            }
        }
    }

    func sendKeyboardToServer(keys: Set<KeyboardKey>) {
        client.send(Array(keys))
    }

    func connect() {
        self.serverError = nil

        client.connect(
            to: URL(string: "ws://192.168.68.131:8089")!
        )
    }

    func disconnect() {
        client.disconnect()

        Task {
            await receiver?.flush(removingDisplayedImage: true)
        }
    }

}

#Preview {
    NavigationStack {
        IOSContentView()
    }
}

#endif
