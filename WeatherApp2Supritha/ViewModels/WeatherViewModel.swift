//  Author: Supritha Sreekanth (991595041)
//  WeatherViewModel.swift
//  WeatherApp2Supritha
//
//  Created by user288764 on 12/8/25.
//
import Foundation
import Combine

@MainActor
final class WeatherViewModel: ObservableObject {
    @Published var city: String = ""
    @Published var weather: WeatherData?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let service = WeatherService()
    private let sessionManager = WeatherSessionManager.shared

    init() {
        // Watch listens for updates coming from iPhone
        #if os(watchOS)
        WeatherSessionManager.shared.$latestFromPhone
            .receive(on: RunLoop.main)
            .sink { [weak self] value in
                self?.weather = value
            }
            .store(in: &cancellables)
        #endif
    }

    func submit() {
        Task { await fetch() }
    }

    func fetch() async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await service.fetchWeather(for: city)
            weather = result
            #if os(iOS)
            sessionManager.pushToWatch(result) // keep watch in sync
            // for debugging
            print("iOS pushed to watch: \(result.city) \(result.currentC)°C")
            #endif
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
        isLoading = false
    }

    #if os(watchOS)
    private var cancellables: Set<AnyCancellable> = []
    #endif
}

#if os(watchOS)
import Combine
#endif


