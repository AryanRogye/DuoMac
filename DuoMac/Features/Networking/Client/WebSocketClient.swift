//
//  WebSocketClient.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation
import Network
import SnapCoreEngine
import CoreMedia

@Observable
final class WebSocketClient: NSObject, URLSessionWebSocketDelegate {

    /// Server Socket
    private var socket: URLSessionWebSocketTask?

    /// Task everything runs on
    private var receiveTask: Task<Void, Never>?

    /// message for the caller to set
    var onMessage: ((ClientPacketType?) -> Void)?

    /// When disconnected to the server
    var onDisconnect: ((String) -> Void)?

    /// Flag to know if we're connected to the server or not
    var isConnected: Bool = false

    /// session which the class uses to set the delegate on
    var session: URLSession?

    override init() {
        super.init()
        self.session = .init(
            configuration: .default,
            delegate: self,
            delegateQueue: .main
        )
    }

    deinit {
        disconnect()
    }

    func send(_ keys: [KeyboardKey]) {
        let packet = KeyboardKeyEncoding.encode(keys: keys)
        send(data: packet)
    }

    func send(_ trackpad: TrackpadEvent) {
        let packet = TrackpadEncoding.encode(trackpad: trackpad)
        send(data: packet)
    }

    private func send(data: Data) {
        guard let socket else { return }
        socket.send(.data(data)) { error in
            if let error {
                print("Send Error: \(error)")
            }
        }
    }
}

// MARK: - Connection
extension WebSocketClient {

    /// Function to connect to the server
    func connect(to url: URL) {

        guard let session else { return }

        /// Disconnect to anything connected already
        disconnect()

        /// create a websocket connection
        let socket = session.webSocketTask(with: url)
        self.socket = socket
        socket.resume()

        receiveTask = Task { [weak self] in
            do {
                while !Task.isCancelled {
                    let message = try await socket.receive()
                    guard let self else { return }

                    switch message {
                    case .data(let data):
                        self.onMessage?(self.handleMessage(info: data))
                    default:
                        break
                    }
                }
            } catch {
                if !Task.isCancelled {
                    self?.handleDisconnect(error.localizedDescription)
                }
            }
        }
    }

    func disconnect() {
        receiveTask?.cancel()
        receiveTask = nil
        socket?.cancel(with: .goingAway, reason: nil)
        socket = nil
        isConnected = false
    }
}

// MARK: - Server Messages
extension WebSocketClient {

    /// Server sends data over to us
    func handleMessage(info: Data) -> ClientPacketType? {
        var data = info

        /// Get a packet type which is always the first byte
        guard let packetType = Self.getPacketType(from: &data) else { return nil }

        switch packetType {

        /// Decode Video
        case .video:
            guard let result = VideoPacketHandler.getVideoBuffer(from: &data) else {
                return nil
            }
            return .video(result.buffer, result.time)
        /// Decode Audio
        case .audio:
            guard let result = AudioPacketHandler.getAudioBuffer(from: &data) else {
                return nil
            }
            return .audio(result.data, result.cookie, result.time)
        /// Decode String
        case .string:
            guard let string = StringPacketHandler.getStringBuffer(from: &data) else { return nil }
            return .string(string)
        /// Keyboard not handled by client
        case .keyboard:
            return nil
        /// Trackpad not handled by client
        case .trackpad:
            return nil
        }
    }

}

// MARK: - Delegate
extension WebSocketClient {

    func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didOpenWithProtocol protocol: String?
    ) {
        self.isConnected = true
    }

    func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
        reason: Data?
    ) {
        self.handleDisconnect("\(closeCode.rawValue)")
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didCompleteWithError error: Error?
    ) {
        if let error {
            self.handleDisconnect(error.localizedDescription)
        }
    }
}

// MARK: - Error
extension WebSocketClient {
    private func handleDisconnect(_ reason: String) {
        guard socket != nil else { return }

        isConnected = false
        onDisconnect?(reason)
    }
}

// MARK: - Helpers
extension WebSocketClient {
    /// Packet Type is always the first byte this lets us know what kind of
    /// data we're getting back
    private static func getPacketType(from data: inout Data) -> PacketType? {

        /// make sure that we have 1 byte of size
        guard data.count >= 1 else { return nil }

        /// get the packet type raw + drop the first byte so we can keep going
        let packetTypeRaw = data.oneByteValue()
        data = data.dropFirst(1)

        /// convert to the packet type
        guard let packetType = PacketType(rawValue: packetTypeRaw) else { return nil }
        return packetType
    }
}
