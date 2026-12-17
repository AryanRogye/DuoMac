//
//  VideoDisplayView.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

#if os(iOS)

import SwiftUI
import AVFoundation

struct VideoDisplayView: UIViewRepresentable {

    let synchronizer: AVSampleBufferRenderSynchronizer
    let audioRenderer: AVSampleBufferAudioRenderer

    let onLayerReady: (AVSampleBufferVideoRenderer.Receiver, AVSampleBufferAudioRenderer.Receiver) -> Void

    func makeUIView(context: Context) -> VideoView {
        let view = VideoView()

        view.displayLayer.videoGravity = .resizeAspect

        let receiver = synchronizer.sampleBufferReceiver(
            adding: view.displayLayer.sampleBufferRenderer
        )
        let audioReceiver = synchronizer.sampleBufferReceiver(
            adding: audioRenderer
        )

        onLayerReady(receiver, audioReceiver)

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

    init() {
        super.init(frame: .zero)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .black
        isOpaque = true
    }
}

#endif
