//
//  WeatherSessionManager.swift
//  WeatherApp2Supritha
//
//  Created by user288764 on 12/8/25.
//

import Foundation
import Combine
import WatchConnectivity

private let weatherKey = "weather_data_json"

@MainActor
final class WeatherSessionManager: NSObject, ObservableObject {
    static let shared = WeatherSessionManager()

    @Published var latestFromPhone: WeatherData?

    private var session: WCSession? = WCSession.isSupported() ? WCSession.default : nil

    override init() {
        super.init()
        session?.delegate = self
        session?.activate()
    }

    // iOS: push last weather to watch
    func pushToWatch(_ weather: WeatherData) {
        guard let session else { return }
        do {
            let json = try JSONEncoder().encode(weather)
            let str = String(data: json, encoding: .utf8) ?? ""
            try session.updateApplicationContext([weatherKey: str])
        } catch {
            print("WC updateApplicationContext error: \(error)")
        }
    }

    // watchOS: receive JSON and publish
    private func received(weatherJSONString: String) {
        if let data = weatherJSONString.data(using: .utf8),
           let weather = try? JSONDecoder().decode(WeatherData.self, from: data) {
            latestFromPhone = weather
        }
    }
}

extension WeatherSessionManager: WCSessionDelegate {
    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) { }
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    #endif

    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) { }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        if let str = applicationContext[weatherKey] as? String {
            Task { @MainActor in
                self.received(weatherJSONString: str)
            }
        }
    }
}
