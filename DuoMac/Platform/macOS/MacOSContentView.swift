//
//  MacOSContentView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

#if os(macOS)

import SwiftUI
import SnapCore
import SnapCoreEngine
import CoreMedia
import CoreGraphics

struct MacOSContentView: View {

    @State private var vm = ViewModel()

    var body: some View {
        Form {
            Section("Status") {
                HStack {
                    Text("Server")
                    Spacer()
                    Text(vm.server.isServerStarted ? "Started" : "Not Started")
                }
                if let serverState = vm.serverState {
                    HStack {
                        Text("Server State")
                        Spacer()
                        Text(serverState.rawValue)
                    }
                }
                HStack {
                    Text("Client Connected")
                    Spacer()
                    Text(vm.server.isClientConnected ? "True" : "False")
                }
            }
            Section("Keys") {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 12) {
                        ForEach(Array(vm.heldKeys), id: \.self) { key in
                            Text(key.name)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .frame(height: 50)
                .listRowInsets(.init())
            }
            Section("Trackpad") {
                if let lastTrackpadEvent = vm.lastTrackpadEvent {
                    Text(lastTrackpadEvent.name)
                }
            }
        }
        .formStyle(.grouped)
        .onDisappear {
            vm.stop()
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                if vm.server.isClientConnected {
                    Button{} label: {
                        Image(systemName: "person.crop.circle.badge.checkmark")
                    }
                }
            }
            ToolbarItem(placement: .primaryAction) {
                if vm.server.isServerStarted {
                    Button{} label: {
                        Image(systemName: "checkmark.icloud")
                    }
                }
            }
            ToolbarSpacer(.fixed)
            ToolbarItem(placement: .primaryAction) {
                Button {
                    if vm.isRecording {
                        vm.stop()
                    } else {
                        vm.start()
                    }
                } label: {
                    Image(systemName: vm.isRecording
                          ? "stop.fill"
                          : "play.fill"
                    )
                }
            }
        }
        .onReceive(
            NotificationCenter.default.publisher(
                for: NSApplication.willTerminateNotification
            )
        ) { _ in
            vm.server.stop()
        }
    }
}

@Observable
@MainActor
final class ViewModel {

    /// Recording Properties
    let recorder = ScreenRecordService()
    var isRecording: Bool = false
    var recordingTask: Task<Void, Never>?
    var frame: NSRect?

    /// Encoder
    let videoEncoder = VideoEncoder()
    let audioEncoder = AudioEncoder()

    /// Server
    let server = WebSocketServer()
    var clientState: WebSocketClientState?
    var serverState: WebSocketServerState?

    /// Error Properites
    var error: String?
    var showError: Bool = false

    let ciContext = CIContext()
    var image: CGImage?


    /// Keyboard Properties
    private let keyboardInjector = KeyboardInjector()
    private(set) var heldKeys: Set<KeyboardKey> = []

    /// Trackpad Properties
    private let trackpadInjector = TrackpadInjector()
    private(set) var lastTrackpadEvent: TrackpadEvent?

    init() {
        if !PermissionService.hasAccessibilityPermission {
            PermissionService.requestAccessibilityPermission()
        }
        recorder.onScreenFrame = { sample in
            let buffer: CMSampleBuffer = sample.buffer
            guard sample.shouldAppend,
                  let pixelBuffer = CMSampleBufferGetImageBuffer(sample.buffer) else { return }

            let now = CMTime(
                seconds: Date().timeIntervalSince1970,
                preferredTimescale: 1_000_000
            )

            self.videoEncoder.encode(sampleBuffer: buffer) { data, formatDescription in
                self.server.sendVideo(data, formatDescription: formatDescription, withTime: now)
            }

            let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
            self.image = self.ciContext.createCGImage(ciImage, from: ciImage.extent)
        }
        recorder.onAudioFrame = { sample in
            let buffer: CMSampleBuffer = sample.buffer

            guard sample.shouldAppend else { return }

            guard let format = AudioEncoder.getFormat(from: buffer) else {
                return
            }

            let now = CMTime(
                seconds: Date().timeIntervalSince1970,
                preferredTimescale: 1_000_000
            )

            guard let (data, cookie) = self.audioEncoder.encode(
                buffer,
                usingFormat: format
            ) else {
                return
            }
            self.server.sendAudio(data, withCookie: cookie, withTime: now)
        }

        server.onKeys = { keys in
            self.handleKeyboardState(Set(keys))
        }
        server.onTrackpad = { trackpad in
            self.handleTrackpadState(trackpad)
        }
        server.clientConnectionStatus = { status in
            switch status {
            case .failed, .cancelled:
                self.trackpadInjector.endDrag()
            default:
                break
            }
            self.clientState = status
        }
        server.serverConnectionStatus = { status in
            self.serverState = status
        }
    }

    public func sendTest() {
        self.server.sendTest(string: "Hello")
    }

    /// Recorder Related
    public func start() {
        guard recordingTask == nil else { return }

        guard let frame = NSScreen.screens.first?.frame else { return }
        self.frame = frame

        do {
            try server.start(port: 8089)
        } catch {
            self.error = error.localizedDescription
            self.showError = true
            return
        }

        recordingTask = Task {
            defer { recordingTask = nil }
            do {
                try await recorder.startRecordingMainDisplay(
                    capturesAudio: true
                )
                isRecording = true
            } catch {
                self.error = error.localizedDescription
                self.showError = true
            }
        }
    }

    public func stop() {
        trackpadInjector.endDrag()
        guard recordingTask == nil else { return }
        recordingTask = Task {
            defer { recordingTask = nil }
            await recorder.stopRecording()
            isRecording = false
            self.image = nil
            server.stop()
        }
    }

    func handleKeyboardState(_ incomingKeys: Set<KeyboardKey>) {
        let pressed = incomingKeys.subtracting(heldKeys)
        let released = heldKeys.subtracting(incomingKeys)

        /// Release ordinary keys before modifiers.
        for key in released.sorted(by: { $0.modifierFlag == nil && $1.modifierFlag != nil }) {
            heldKeys.remove(key)
            keyboardInjector.keyUp(key.cgEventKey, flags: heldModifierFlags)
        }

        /// Press modifiers before ordinary keys when both arrive together.
        for key in pressed.sorted(by: { $0.modifierFlag != nil && $1.modifierFlag == nil }) {
            heldKeys.insert(key)
            keyboardInjector.keyDown(key.cgEventKey, flags: heldModifierFlags)
        }
    }

    func handleTrackpadState(_ trackpad: TrackpadEvent) {
        guard let frame else { return }
        self.lastTrackpadEvent = trackpad

        switch trackpad {

        case .tap:
            trackpadInjector.tap(onScreen: frame, count: 1)
        case .doubleTap:
            trackpadInjector.tap(onScreen: frame, count: 2)
        case .rightClick:
            trackpadInjector.rightClick(onScreen: frame)
        case .move(let delta):
            trackpadInjector.move(delta: delta, onScreen: frame)
        case .scroll(let delta):
            trackpadInjector.scroll(delta: delta, onScreen: frame)
        case .pinch(_):
            break
        case .dragBegan:
            trackpadInjector.beginDrag(onScreen: frame)
        case .dragMoved(let delta):
            trackpadInjector.drag(delta: delta)
        case .dragEnded:
            trackpadInjector.endDrag()
        }
    }

    private var heldModifierFlags: CGEventFlags {
        heldKeys.reduce(into: CGEventFlags()) { flags, key in
            if let modifierFlag = key.modifierFlag {
                flags.formUnion(modifierFlag)
            }
        }
    }
}

private extension KeyboardKey {
    var modifierFlag: CGEventFlags? {
        switch self {
        case .leftCommand, .rightCommand: .maskCommand
        case .leftShift, .rightShift: .maskShift
        case .leftOption, .rightOption: .maskAlternate
        case .control: .maskControl
        case .globe: .maskSecondaryFn
        default: nil
        }
    }
}

#Preview {
    NavigationStack {
        MacOSContentView()
    }
    .frame(width: 500, height: 300)
}

#endif
