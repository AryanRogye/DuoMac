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

final class WebSocketClient {
    private var socket: URLSessionWebSocketTask?
    private var receiveTask: Task<Void, Never>?

    var onData: ((ClientPacketType?) -> Void)?

    func connect(to url: URL) {
        disconnect()

        let socket = URLSession.shared.webSocketTask(with: url)
        self.socket = socket
        socket.resume()

        receiveTask = Task { [weak self] in
            do {
                while !Task.isCancelled {
                    let message = try await socket.receive()

                    switch message {
                    case .data(let data):
                        self?.onData?(self?.handleMessage(info: data))
                    case .string(let text):
                        print("Received: \(text)")

                    @unknown default:
                        break
                    }
                }
            } catch {
                if !Task.isCancelled {
                    print("WebSocket error: \(error)")
                }
            }
        }
    }

    func disconnect() {
        receiveTask?.cancel()
        receiveTask = nil

        socket?.cancel(with: .goingAway, reason: nil)
        socket = nil
    }

    func send(_ keys: [KeyboardKey]) {
        let packet = KeyboardKeyEncoding.encode(keys: keys)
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

    func handleMessage(info: Data) -> ClientPacketType? {
        var data = info

        guard let packetType = Self.getPacketType(from: &data) else { return nil }

        switch packetType {
        case .video:
            guard let buffer = VideoPacketHandler.getVideoBuffer(from: &data) else { return nil }
            return .video(buffer)
        case .string:
            guard let string = StringPacketHandler.getStringBuffer(from: &data) else { return nil }
            return .string(string)
        /// not handled by the client
        case .keyboard:
            return nil
        }
    }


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
