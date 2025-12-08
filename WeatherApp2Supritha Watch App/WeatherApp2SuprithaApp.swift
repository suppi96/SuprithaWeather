//
//  WeatherApp2SuprithaApp.swift
//  WeatherApp2Supritha Watch App
//
//  Created by user288764 on 12/8/25.
//

import SwiftUI

@main
struct WeatherApp2WatchApp: App {
    var body: some Scene {
        WindowGroup {
            WatchContentView(viewModel: WeatherViewModel())
        }
    }
}
