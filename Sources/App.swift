import SwiftUI

@main
struct MyVpnIosApp: App {
    @StateObject private var manager = XrayManager()
    @AppStorage("xray_config") private var configText: String = """
    {
      "inbounds": [
        {
          "port": 10808,
          "listen": "127.0.0.1",
          "protocol": "socks",
          "settings": { "udp": true }
        }
      ],
      "outbounds": [
        {
          "protocol": "socks",
          "settings": {
            "servers": [
              {
                "address": "ВАШ_IP_США",
                "port": 1080,
                "users": [{ "user": "ЛОГИН", "pass": "ПАРОЛЬ" }]
              }
            ]
          }
        }
      ]
    }
    """

    var body: some Scene {
        NavigationStack {
            VStack(spacing: 20) {
                Text(manager.statusText)
                    .font(.headline)
                    .foregroundStyle(manager.isRunning ? .green : .secondary)

                Button {
                    manager.toggle(configJson: configText)
                } label: {
                    Text(manager.isRunning ? "ОСТАНОВИТЬ" : "ПОДКЛЮЧИТЬ")
                        .font(.title2.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(manager.isRunning ? Color.red : Color.green)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Text("Конфиг Xray (JSON):")
                    .font(.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)

                TextEditor(text: $configText)
                    .font(.system(.caption, design: .monospaced))
                    .padding(8)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding()
            .navigationTitle("myVpn iOS")
        }
        .preferredColorScheme(.dark)
    }
}

