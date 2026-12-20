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
        /// make sure that its openPortrait
        guard self == .openPortrait else { return 0 }

        /// get keyboard height
        let keyboard = keyboardHeight(for: size, regions: regions)

        let divisionHeight = regions.first?.frame.height ?? 0
        return max(0, keyboard - divisionHeight / 2)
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

    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass

    @State private var vm = ViewModel()
    @State private var defaultsManager = DefaultsManager()

    @State private var isLandscape = false
    @State private var keyboardTheme: KeyboardTheme = .defaultTheme

    @State private var showSettings: Bool = false
    @State private var showLatency: Bool = false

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
                    VideoDisplayView(
                        synchronizer: vm.avManager.synchronizer,
                        audioRenderer: vm.avManager.audioManager.audioRenderer
                    ) { videoReceiver, audioReceiver in
                        vm.avManager.videoManager.set(receiver: videoReceiver)
                        vm.avManager.audioManager.set(receiver: audioReceiver)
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
                    if showLatency {
                        VStack {
                            HStack {
                                Spacer()
                                LatencyView(vm: vm)
                                    .offset(y: geo.safeAreaInsets.top)
                            }
                            Spacer()
                        }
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

                    KeyboardView(
                        defaultsManager: defaultsManager,
                        showLatency: $showLatency,
                        keyboardTheme: keyboardTheme,
                        onUpdateKeys: vm.sendKeyboardToServer,
                        onEvent: vm.sendTrackpadToServer,
                    )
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
        .alert(isPresented: $vm.avManager.audioManager.showError) {
            Alert(
                title: Text("Error"),
                message: Text("\(vm.avManager.audioManager.error, default: "Unknown Error")")
            )
        }
        .onGeometryChange(for: Bool.self) { geometry in
            geometry.size.width > geometry.size.height
        } action: { isLandscape in
            self.isLandscape = isLandscape
        }
        .sheet(isPresented: $showSettings) {
            iOSSettingsView(defaultsManager: defaultsManager)
        }
        .toolbar {
            if duoLayout == .closedPortrait || duoLayout == .closedLandscape || duoLayout == .openLandscape {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showLatency.toggle()
                    } label: {
                        Image(systemName: "chart.xyaxis.line")
                    }
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gear")
                }
            }
            ToolbarItem(placement: .primaryAction) {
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
    var serverError: String? = nil

    var isConnected: Bool {
        client.isConnected
    }

    var avManager = AVManager()

    var videoLatency: [LatencySample] = []
    var audioLatency: [LatencySample] = []

    init() {
        self.client.onDisconnect = { disconnectStatus in
            self.serverError = disconnectStatus
            self.disconnect()
        }
        self.client.onMessage = { info in
            guard let type = info else { return }

            switch type {
            case .video(let buffer, let time):

                let receivedLatency = self.latency(sentTime: time)
                self.avManager.setSynchronizerRate(time)
                self.avManager.videoManager.enqueue(buffer: buffer, time: time)
                let decodedLatency = self.latency(sentTime: time)

                Task { @MainActor in
                    self.appendVideoLatency(
                        sample: LatencySample(
                            timestamp: .now,
                            receivedLatency: receivedLatency,
                            decodedLatency: decodedLatency
                        )
                    )
                }

            case .audio(let audioData, let cookie, let time):

                let receivedLatency = self.latency(sentTime: time)
                self.avManager.setSynchronizerRate(time)
                self.avManager.audioManager.enqueue(audioData: audioData, cookie: cookie, time: time)
                let decodedLatency = self.latency(sentTime: time)

                Task { @MainActor in
                    self.appendAudioLatency(
                        sample: LatencySample(
                            timestamp: .now,
                            receivedLatency: receivedLatency,
                            decodedLatency: decodedLatency
                        )
                    )
                }

            case .string:
                return
            case .keyboard:
                return
            }
        }
    }

    private let window: TimeInterval = 10

    private func appendVideoLatency(sample: LatencySample) {
        videoLatency.append(sample)
        let cutoff = sample.timestamp.addingTimeInterval(-window)
        videoLatency.removeAll { $0.timestamp < cutoff }
    }

    private func appendAudioLatency(sample: LatencySample) {
        audioLatency.append(sample)
        let cutoff = sample.timestamp.addingTimeInterval(-window)
        audioLatency.removeAll { $0.timestamp < cutoff }
    }

    private func latency(sentTime: CMTime) -> Double {
        let now = CMTime(
            seconds: Date().timeIntervalSince1970,
            preferredTimescale: 1_000_000
        )

        /// time will most likely be ahead than now
        let diff = now - sentTime
        let milliseconds = diff.seconds * 1000

        return milliseconds
    }

    func sendKeyboardToServer(keys: Set<KeyboardKey>) {
        client.send(Array(keys))
    }

    func sendTrackpadToServer(event: TrackpadEvent) {
        client.send(event)
    }

    func connect() {
        self.serverError = nil

        client.connect(
            to: URL(string: "ws://192.168.68.131:8089")!
        )
    }

    func disconnect() {
        client.disconnect()
        self.avManager.clearFlags()
    }
}

#Preview {
    NavigationStack {
        IOSContentView()
    }
}

#endif
