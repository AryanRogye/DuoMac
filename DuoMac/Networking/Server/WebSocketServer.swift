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

    init() {
        websocketOptions.autoReplyPing = true
        parameters.defaultProtocolStack.applicationProtocols
            .insert(websocketOptions, at: 0)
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
                    print("Client connected!")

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
