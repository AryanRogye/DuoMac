//
//  WebSocketServer.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation
import Network
import CoreMedia
import AVFoundation

enum WebSocketServerError: LocalizedError {
    case cantCreatePort

    var errorDescription: String? {
        switch self {
        case .cantCreatePort:
            "Cant Create Port"
        }
    }
}

enum WebSocketClientState {
    case ready
    case failed(String)
    case cancelled
    case preparing

    var rawValue: String {
        switch self {
        case .ready:
            "Ready"
        case .failed(let string):
            "Failed: \(string)"
        case .cancelled:
            "Cancelled"
        case .preparing:
            "Preparing"
        }
    }
}

enum WebSocketServerState {
    case listening
    case failed(String)
    case cancelled

    var rawValue: String {
        switch self {
        case .listening:
            "Listening"
        case .failed(let string):
            "Failed: \(string)"
        case .cancelled:
            "Cancelled"
        }
    }
}

@Observable
final class WebSocketServer {

    private let parameters = NWParameters.tcp
    private let websocketOptions = NWProtocolWebSocket.Options()
    private var listener: NWListener?
    private var client: NWConnection?

    /// Keys that got pressed
    public var onKeys: (([KeyboardKey]) -> Void)?

    /// Trackpad Event That got triggered
    public var onTrackpad: ((TrackpadEvent) -> Void)?

    /// Connection Status
    public var clientConnectionStatus: ((WebSocketClientState) -> Void)?

    /// Server Status
    public var serverConnectionStatus: ((WebSocketServerState) -> Void)?

    /// If Server is started
    public var isServerStarted: Bool {
        listener?.state == .ready
    }

    /// If Client is connected
    public private(set) var isClientConnected = false

    init() {
        websocketOptions.autoReplyPing = true
        parameters.defaultProtocolStack.applicationProtocols
            .insert(websocketOptions, at: 0)
    }

    deinit {
        stop()
    }
}

// MARK: - Start/Stop
extension WebSocketServer {

    public func start(port: UInt16) throws {

        /// we create the port configuration
        guard let p = NWEndpoint.Port(rawValue: port) else {
            throw WebSocketServerError.cantCreatePort
        }

        let listener = try NWListener(
            using: parameters,
            on: p
        )

        /// Connection for client to come
        listener.newConnectionHandler = { [weak self] connection in
            guard let self else {
                connection.cancel()
                return
            }

            /// assign the client connected
            self.client = connection

            /// connection's handler
            connection.stateUpdateHandler = { [weak self, weak connection] state in
                guard let self, let connection else { return }
                switch state {
                case .ready:
                    self.clientConnectionStatus?(.ready)
                    self.isClientConnected = true
                    self.receive(from: connection)

                case .failed(let error):
                    self.clientConnectionStatus?(.failed(error.localizedDescription))
                    self.isClientConnected = false
                    connection.cancel()

                case .cancelled:
                    self.clientConnectionStatus?(.cancelled)
                    if self.client === connection {
                        self.isClientConnected = false
                        self.client = nil
                    }
                case .preparing:
                    self.clientConnectionStatus?(.preparing)

                default:
                    break
                }
            }

            connection.start(queue: .main)
        }

        listener.stateUpdateHandler = { [weak self] state in
            guard let self else {
                return
            }

            switch state {
            case .ready:
                self.serverConnectionStatus?(.listening)

            case .failed(let error):
                self.serverConnectionStatus?(.failed(error.localizedDescription))

            case .cancelled:
                self.serverConnectionStatus?(.cancelled)

            default:
                break
            }
        }

        listener.start(queue: .main)

        self.listener = listener
    }

    public func stop() {
        listener?.cancel()
        listener = nil

        client?.cancel()
        client = nil
    }

}

// MARK: - Send Messaging
extension WebSocketServer {

    public func sendTest(string: String) {
        guard let client else { return }

        let packet = StringPacketEncoding.encode(string: string)
        self.send(packet: packet, to: client, withIdentifier: "string")
    }

    public func sendAudio(_ data: Data, withCookie cookie: Data, withTime time: CMTime) {
        guard let client else { return }

        let packet = AudioPacketEncoder.encode(
            data,
            withMagicCookie: cookie,
            withTime: time
        )

        self.send(packet: packet, to: client, withIdentifier: "audio")
    }

    public func sendVideo(_ data: Data, formatDescription: CMFormatDescription, withTime time: CMTime) {
        guard let client else { return }

        guard let packet = VideoPacketEncoder.encode(
            data,
            withFormatDescription: formatDescription,
            withTime: time
        ) else {
            return
        }

        self.send(packet: packet, to: client, withIdentifier: "video")
    }

    private func send(packet: Data, to client: NWConnection, withIdentifier identifer: String) {
        let metadata = NWProtocolWebSocket.Metadata(opcode: .binary)

        let context = NWConnection.ContentContext(
            identifier: identifer,
            metadata: [metadata]
        )

        client.send(
            content: packet,
            contentContext: context,
            isComplete: true,
            completion: .contentProcessed { error in
                if let error {
                    print("Send error: \(error)")
                }
            }
        )
    }

}

// MARK: - Client Message Handling
extension WebSocketServer {

    private func receive(from client: NWConnection) {
        client.receiveMessage { [weak self] data, context, isComplete, error in
            if let error {
                print("Receive error: \(error)")
                client.cancel()
                return
            }

            let metadata = context?.protocolMetadata(definition: NWProtocolWebSocket.definition)
                as? NWProtocolWebSocket.Metadata
            if metadata?.opcode == .close {
                client.cancel()
                return
            }

            if let data {
                self?.handleMessage(data: data)
            }

            // Listen for the next message
            self?.receive(from: client)
        }
    }

    private func handleMessage(data info: Data) {
        var data = info

        guard let packetType = Self.getPacketType(from: &data) else { return }

        switch packetType {
        case .video:
            return
        case .audio:
            return
        case .string:
            return
        case .keyboard:
            let keys = KeyboardPacketHandler.getKeys(from: &data)
            self.onKeys?(keys)
        case .trackpad:
            guard let trackpad = TrackpadPacketHandler.getTrackpad(from: &data) else { return }
            self.onTrackpad?(trackpad)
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
