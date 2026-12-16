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

struct IOSContentView: View {

    @State private var vm = ViewModel()

    var body: some View {
        VStack {
            Text("Status: \(vm.status)")
            Text("String Status: \(vm.stringStatus)")
            VideoDisplayView { receiver in
                vm.receiver = receiver
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    vm.connect()
                } label: {
                    Image(systemName: "externaldrive.connected.to.line.below")
                }
            }
        }
    }
}

struct VideoDisplayView: UIViewRepresentable {

    let onLayerReady: (AVSampleBufferVideoRenderer.Receiver) -> Void
    let synchronizer = AVSampleBufferRenderSynchronizer()

    func makeUIView(context: Context) -> VideoView {
        let view = VideoView()

        view.displayLayer.videoGravity = .resizeAspect

        let receiver = synchronizer.sampleBufferReceiver(adding: view.displayLayer.sampleBufferRenderer)

        onLayerReady(receiver)

        return view
    }

    func updateUIView(_ uiView: VideoView, context: Context) {}
}

final class VideoView: UIView {

    override class var layerClass: AnyClass {
        AVSampleBufferDisplayLayer.self
    }

    var displayLayer: AVSampleBufferDisplayLayer {
        layer as! AVSampleBufferDisplayLayer
    }
}

@Observable
@MainActor
final class ViewModel {
    let client = WebSocketClient()
    var status: String = ""
    var stringStatus: String = ""

    var receiver: AVSampleBufferVideoRenderer.Receiver?

    init() {
    }

    func connect() {
        client.onData = { info in

            guard let receiver = self.receiver else { return }
            guard let type = info else { return }

            switch type {
            case .video(let buffer):
                let result = receiver.enqueueImmediately(buffer)
                self.status = "Enqueue Result: \(result)"
            case .string(let string):
                self.stringStatus = "Test String: \(string)"
            }
        }

        client.connect(
            to: URL(string: "ws://192.168.68.131:8089")!
        )
    }
}

#endif
