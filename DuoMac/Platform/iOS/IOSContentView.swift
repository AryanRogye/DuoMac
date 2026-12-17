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
                    VideoDisplayView(
                        synchronizer: vm.synchronizer,
                        audioRenderer: vm.audioRenderer
                    ) { videoReceiver, audioReceiver in
                        vm.videoReceiver = videoReceiver
                        vm.audioReceiver = audioReceiver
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
                        .overlay(alignment: .bottom) {
                            VStack {
                                Text("Video Status: \(vm.videoStatus)")
                                Text("Audio Status: \(vm.audioStatus)")
                            }
                            .foregroundStyle(.white)
                            .padding(.bottom)
                        }
                        .offset(
                            x: duoLayout.keyboardContentLeadingOffset(for: geo),
                            y: duoLayout.topKeyboardContentOffset(for: geo, regions: regions)
                        )
                }
            }
        }
        .task {
            vm.setupAudio()
        }
        .alert(isPresented: $vm.showError) {
            Alert(
                title: Text("Error"),
                message: Text("\(vm.error, default: "Unknown Error")")
            )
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

    let audioDecoder = AudioDecoder()

    var videoStatus: String = ""
    var audioStatus: String = ""
    var stringStatus: String = ""

    let synchronizer = AVSampleBufferRenderSynchronizer()
    let audioRenderer = AVSampleBufferAudioRenderer()

    var videoReceiver: AVSampleBufferVideoRenderer.Receiver?
    var audioReceiver: AVSampleBufferAudioRenderer.Receiver?

    var serverError: String? = nil
    var timeStartAt: CMTime?

    var error: String?
    var showError: Bool = false

    var isConnected: Bool {
        client.isConnected
    }

    private var nextAudioPTS: CMTime?

    init() {
        self.synchronizer.delaysRateChangeUntilHasSufficientMediaData = false

        self.client.onDisconnect = { disconnectStatus in
            self.serverError = disconnectStatus
            self.disconnect()
        }
        self.client.onMessage = { info in
            guard let videoReceiver = self.videoReceiver else { return }
            guard let audioReceiver = self.audioReceiver else { return }
            guard let type = info else { return }

            switch type {
            case .video(let buffer, let time):

                self.setSynchronizerRate(time)

                let result = videoReceiver.enqueueImmediately(buffer)
                self.videoStatus = "Video Enqueue Result: \(result) At Time: \(time.formattedTime)"

            case .audio(let audioData, let cookie, let time):

                self.setSynchronizerRate(time)

                guard let pcmBuffer = self.audioDecoder.decode(withCookie: cookie, audio: audioData) else {
                    return
                }

                let pts = self.nextAudioPTS ?? time

                self.nextAudioPTS = pts + CMTime(
                    value: CMTimeValue(pcmBuffer.frameLength),
                    timescale: CMTimeScale(pcmBuffer.format.sampleRate)
                )

                guard let sampleBuffer = pcmBuffer.toCMSampleBuffer(at: pts) else {
                    return
                }

                let result = audioReceiver.enqueueImmediately(CMReadySampleBuffer(unsafeBuffer: sampleBuffer))

                self.audioStatus = "Audio Enqueue Result: \(result) At Time \(time.formattedTime)"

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

    func setSynchronizerRate(_ time: CMTime) {
        if self.timeStartAt == nil {
            self.timeStartAt = time

            let hostTime = CMClockGetTime(CMClockGetHostTimeClock())

            let startTime = CMTimeAdd(
                hostTime,
                CMTime(value: 100, timescale: 1000)
            )

            synchronizer.setRate(
                1.0,
                time: time,
                atHostTime: startTime
            )
        }
    }

    func setupAudio() {
        Task.detached {
            do {
                try AVAudioSession.sharedInstance().setCategory(.playback)
                try AVAudioSession.sharedInstance().setActive(true)
            } catch {
                Task { @MainActor in
                    self.error = error.localizedDescription
                    self.showError = true
                }
            }
        }
    }

    func connect() {
        self.serverError = nil

        client.connect(
            to: URL(string: "ws://192.168.68.131:8089")!
        )
    }

    func disconnect() {
        self.timeStartAt = nil
        self.nextAudioPTS = nil
        client.disconnect()

        Task {
            await videoReceiver?.flush(removingDisplayedImage: true)
            audioReceiver?.flush()
        }
    }

}

#Preview {
    NavigationStack {
        IOSContentView()
    }
}

#endif
