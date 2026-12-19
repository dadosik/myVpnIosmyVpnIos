import Foundation
import AVFoundation
import LibXray

@MainActor
final class XrayManager: ObservableObject {
    @Published var isRunning = false
    @Published var statusText = "Отключено"
    private var audioPlayer: AVAudioPlayer?

    func toggle(configJson: String) {
        if isRunning {
            stop()
        } else {
            start(configJson: configJson)
        }
    }

    func start(configJson: String) {
        startSilentBackgroundAudio()

        DispatchQueue.global(qos: .userInitiated).async {
            let request: [String: Any] = [
                "apiVersion": 3,
                "method": "runXray",
                "payload": [
                    "xrayJson": configJson
                ]
            ]
            if let reqData = try? JSONSerialization.data(withJSONObject: request),
               let reqString = String(data: reqData, encoding: .utf8) {
                _ = LibXrayInvoke(reqString)
            }
        }

        isRunning = true
        statusText = "Работает • SOCKS5 127.0.0.1:10808"
    }

    func stop() {
        let request: [String: Any] = [
            "apiVersion": 3,
            "method": "stopXray",
            "payload": [:]
        ]
        if let reqData = try? JSONSerialization.data(withJSONObject: request),
           let reqString = String(data: reqData, encoding: .utf8) {
            _ = LibXrayInvoke(reqString)
        }

        audioPlayer?.stop()
        isRunning = false
        statusText = "Отключено"
    }

    private func startSilentBackgroundAudio() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: .mixWithOthers)
        try? session.setActive(true)
    }
}
