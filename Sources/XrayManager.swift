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
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let configPath = docs.appendingPathComponent("config.json")

        do {
            try configJson.write(to: configPath, atomically: true, encoding: .utf8)
            startSilentBackgroundAudio()

            let datDir = docs.path
            let configFile = configPath.path

            DispatchQueue.global(qos: .userInitiated).async {
                let req = [
                    "datDir": datDir,
                    "configPath": configFile
                ]
                if let reqData = try? JSONSerialization.data(withJSONObject: req),
                   let reqBase64 = reqData.base64EncodedString() as String? {
                    _ = LibXrayRunXray(reqBase64)
                }
            }

            isRunning = true
            statusText = "Работает • SOCKS5 127.0.0.1:10808"
        } catch {
            statusText = "Ошибка конфига: \(error.localizedDescription)"
        }
    }

    func stop() {
        _ = LibXrayStopXray()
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

