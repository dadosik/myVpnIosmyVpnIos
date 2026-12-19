import SwiftUI

@main
struct MyVpnIosApp: App {
    @StateObject private var manager = XrayManager()

    private let proxyHost = "95.164.202.72"
    private let proxyPort = 9215
    private let proxyUser = "pVNN0E"
    private let proxyPass = "NeAaHb"

    private var generatedConfigJson: String {
        """
        {
          "inbounds": [
            {
              "port": 10808,
              "listen": "127.0.0.1",
              "protocol": "socks",
              "settings": { "udp": true }
            },
            {
              "port": 10809,
              "listen": "127.0.0.1",
              "protocol": "http",
              "settings": {}
            }
          ],
          "outbounds": [
            {
              "protocol": "socks",
              "settings": {
                "servers": [
                  {
                    "address": "\(proxyHost)",
                    "port": \(proxyPort),
                    "users": [
                      { "user": "\(proxyUser)", "pass": "\(proxyPass)" }
                    ]
                  }
                ]
              }
            }
          ]
        }
        """
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                VStack(spacing: 32) {
                    Spacer()

                    Image(systemName: manager.isRunning ? "shield.checkered" : "shield.slash")
                        .font(.system(size: 80))
                        .foregroundStyle(manager.isRunning ? .green : .secondary)

                    Text(manager.statusText)
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(manager.isRunning ? .green : .secondary)

                    Button {
                        manager.toggle(configJson: generatedConfigJson)
                    } label: {
                        Text(manager.isRunning ? "ОТКЛЮЧИТЬ" : "ПОДКЛЮЧИТЬ")
                            .font(.title2.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 22)
                            .background(manager.isRunning ? Color.red : Color.green)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    }

                    Spacer()
                }
                .padding(24)
                .navigationTitle("myVpn iOS")
            }
            .preferredColorScheme(.dark)
        }
    }
}
