//  Author: Supritha Sreekanth (991595041)
//  WeatherService.swift
//  WeatherApp2Supritha
//
//  Created by user288764 on 12/8/25.
//

import Foundation

enum WeatherServiceError: Error, LocalizedError {
    case invalidCity
    case invalidURL
    case badStatus(Int)
    case decodingFailed
    case missingAPIKey

    var errorDescription: String? {
        switch self {
        case .invalidCity: return "Please enter a city name."
        case .invalidURL: return "Failed to build request URL."
        case .badStatus(let code): return "Server returned status \(code)."
        case .decodingFailed: return "Could not read the weather data."
        case .missingAPIKey: return "Missing OpenWeatherMap API key."
        }
    }
}

final class WeatherService {
    private let apiKey: String = "YOUR_API_KEY_HERE" // ← put your key

    /// Fetch current weather by city name
    func fetchWeather(for city: String) async throws -> WeatherData {
        let trimmed = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw WeatherServiceError.invalidCity }
        guard !apiKey.isEmpty && apiKey != "YOUR_API_KEY_HERE" else {
            throw WeatherServiceError.missingAPIKey
        }

        var comps = URLComponents(string: "https://api.openweathermap.org/data/2.5/weather")
        comps?.queryItems = [
            URLQueryItem(name: "q", value: trimmed),         // ← String
            URLQueryItem(name: "appid", value: apiKey),      // ← String
            URLQueryItem(name: "units", value: "metric")     // ← String
        ]

        guard let url = comps?.url else { throw WeatherServiceError.invalidURL }

        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw WeatherServiceError.badStatus(http.statusCode)
        }

        do {
            let decoded = try JSONDecoder().decode(WeatherAPIResponse.self, from: data)
            return WeatherData(
                city: decoded.name,
                currentC: decoded.main.temp,
                minC: decoded.main.temp_min,
                maxC: decoded.main.temp_max,
                lat: decoded.coord.lat,
                lon: decoded.coord.lon
            )
        } catch {
            throw WeatherServiceError.decodingFailed
        }
    }
}
