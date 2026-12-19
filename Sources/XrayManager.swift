import Foundation
import AVFoundation
import LibXray

@MainActor
final class XrayManager: ObservableObject {
    @Published var isRunning = false
    @Published var statusText = "Отключено"
    private var audioEngine: AVAudioEngine?

    func toggle(configJson: String) {
        if isRunning {
            stop()
        } else {
            start(configJson: configJson)
        }
    }

    func start(configJson: String) {
        startSilentAudioKeepAlive()

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let request: [String: Any] = [
                "apiVersion": 3,
                "method": "runXray",
                "payload": [
                    "xrayJson": configJson
                ]
            ]
            guard let reqData = try? JSONSerialization.data(withJSONObject: request),
                  let reqString = String(data: reqData, encoding: .utf8) else { return }

            var responseText = ""
            reqString.withCString { cStr in
                if let resPtr = CGoInvoke(UnsafeMutablePointer(mutating: cStr)) {
                    responseText = String(cString: resPtr)
                    free(resPtr)
                }
            }

            Task { @MainActor in
                if responseText.contains("\"success\":true") || responseText.isEmpty {
                    self?.isRunning = true
                    self?.statusText = "Работает в фоне\nSOCKS5: 127.0.0.1:10808 | HTTP: 127.0.0.1:10809"
                } else {
                    self?.stop()
                    self?.statusText = "Ошибка Xray: \(responseText)"
                }
            }
        }
    }

    func stop() {
        let request: [String: Any] = [
            "apiVersion": 3,
            "method": "stopXray",
            "payload": [:]
        ]
        if let reqData = try? JSONSerialization.data(withJSONObject: request),
           let reqString = String(data: reqData, encoding: .utf8) {
            reqString.withCString { cStr in
                if let resPtr = CGoInvoke(UnsafeMutablePointer(mutating: cStr)) {
                    free(resPtr)
                }
            }
        }

        audioEngine?.stop()
        audioEngine = nil
        isRunning = false
        statusText = "Отключено"
    }

    private func startSilentAudioKeepAlive() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: .mixWithOthers)
        try? session.setActive(true)

        let engine = AVAudioEngine()
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        let sourceNode = AVAudioSourceNode { _, _, frameCount, audioBufferList -> OSStatus in
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for buffer in ablPointer {
                memset(buffer.mData, 0, Int(buffer.mDataByteSize))
            }
            return noErr
        }
        engine.attach(sourceNode)
        engine.connect(sourceNode, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.0
        try? engine.start()
        self.audioEngine = engine
    }
}
