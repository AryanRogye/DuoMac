//
//  WebSocketServer.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import Foundation
import Network
import CoreMedia

final class WebSocketServer {

    let parameters = NWParameters.tcp
    let websocketOptions = NWProtocolWebSocket.Options()
    var listener: NWListener?
    private var client: NWConnection?
    var onKeys: (([KeyboardKey]) -> Void)?

    init() {
        websocketOptions.autoReplyPing = true
        parameters.defaultProtocolStack.applicationProtocols
            .insert(websocketOptions, at: 0)
    }

    deinit {
        stop()
    }

    public func stop() {
        listener?.cancel()
        listener = nil

        client?.cancel()
        client = nil

        onKeys?([])
    }

    public func start() throws {
        listener = try NWListener(
            using: parameters,
            on: 8089
        )

        listener!.newConnectionHandler = { connection in
            self.client = connection
            print("New client: \(connection.endpoint)")

            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    self.receive(from: connection)

                case .failed(let error):
                    print("Client failed: \(error)")

                case .cancelled:
                    print("Client disconnected")

                default:
                    break
                }
            }

            connection.start(queue: .main)
        }

        listener!.stateUpdateHandler = { state in
            print("Listener state: \(state)")
        }

        listener!.start(queue: .main)
    }

    private func receive(from client: NWConnection) {
        client.receiveMessage { [weak self] data, context, isComplete, error in
            if let error {
                print("Receive error: \(error)")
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
        case .string:
            return
        case .keyboard:
            let keys = KeyboardPacketHandler.getKeys(from: &data)
            self.onKeys?(keys)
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


    public func sendTest(string: String) {
        guard let client else { return }

        let packet = StringPacketEncoding.encode(string: string)
        self.send(packet: packet, to: client, withIdentifier: "string")
    }

    public func sendVideo(_ data: Data, formatDescription: CMFormatDescription) {
        guard let client else { return }

        guard let packet = VideoPacketEncoder.encode(
            data,
            withFormatDescription: formatDescription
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
