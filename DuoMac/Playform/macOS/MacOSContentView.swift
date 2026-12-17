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

struct MacOSContentView: View {

    @State private var vm = ViewModel()

    var body: some View {
        VStack {
            if let image = vm.image {
                Image(decorative: image, scale: 1.0)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 300)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                if vm.isRecording {
                    Button {
                        vm.sendTest()
                    } label: {
                        Text("Send Test")
                    }
                }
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
    }
}

@Observable
@MainActor
final class ViewModel {

    /// Recording Properties
    let recorder = ScreenRecordService()
    var isRecording: Bool = false
    var recordingTask: Task<Void, Never>?

    /// Encoder
    let encoder = VideoEncoder()

    /// Server
    let server = WebSocketServer()

    /// Error Properites
    var error: String?
    var showError: Bool = false

    let ciContext = CIContext()
    var image: CGImage?

    init() {
        recorder.onScreenFrame = { sample in
            let buffer: CMSampleBuffer = sample.buffer
            guard sample.shouldAppend,
                  let pixelBuffer = CMSampleBufferGetImageBuffer(sample.buffer) else { return }

            self.encoder.encode(sampleBuffer: buffer) { data, formatDescription in
                self.server.sendVideo(data, formatDescription: formatDescription)
            }

            let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
            self.image = self.ciContext.createCGImage(ciImage, from: ciImage.extent)
        }
    }

    public func sendTest() {
        self.server.sendTest(string: "Hello")
    }

    /// Recorder Related
    public func start() {
        guard recordingTask == nil else { return }

        do {
            try server.start()
        } catch {
            self.error = error.localizedDescription
            self.showError = true
            return
        }

        recordingTask = Task {
            defer { recordingTask = nil }
            do {
                try await recorder.startRecordingMainDisplay()
                isRecording = true
            } catch {
                self.error = error.localizedDescription
                self.showError = true
            }
        }
    }

    public func stop() {
        guard recordingTask == nil else { return }
        recordingTask = Task {
            defer { recordingTask = nil }
            await recorder.stopRecording()
            isRecording = false
            self.image = nil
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
