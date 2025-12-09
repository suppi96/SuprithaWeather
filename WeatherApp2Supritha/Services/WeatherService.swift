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
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidCity: return "Please enter a city name."
        case .invalidURL: return "Failed to build request URL."
        case .badStatus(let code): return "Server returned status \(code)."
        case .decodingFailed: return "Could not read the weather data."
        case .missingAPIKey: return "Missing WeatherAPI key."
        case .unauthorized: return "Invalid or inactive WeatherAPI key."
        }
    }
}

final class WeatherService {
    private let apiKey: String = "cc0ccc5ebd3641b9b91225200250812"

    func fetchWeather(for city: String) async throws -> WeatherData {
        let trimmed = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw WeatherServiceError.invalidCity }
        guard !apiKey.isEmpty && apiKey != "YOUR_WEATHERAPI_KEY_HERE" else {
            throw WeatherServiceError.missingAPIKey
        }

        var comps = URLComponents(string: "https://api.weatherapi.com/v1/current.json")
        comps?.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "q", value: trimmed), // city name (can also be zip or "lat,lon")
            URLQueryItem(name: "aqi", value: "no")
        ]
        guard let url = comps?.url else { throw WeatherServiceError.invalidURL }

        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            // WeatherAPI error payload example:
            // { "error": { "code": 2006, "message": "API key is invalid." } }
            if let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let err = obj["error"] as? [String: Any],
               let msg = err["message"] as? String {
                print("WeatherAPI error \(http.statusCode): \(msg)")
            }
            if http.statusCode == 401 {
                throw WeatherServiceError.unauthorized
            }
            throw WeatherServiceError.badStatus(http.statusCode)
        }

        do {
            let decoded = try JSONDecoder().decode(WeatherAPIComResponse.self, from: data)
            //for decoding purposes
            print("iOS fetched OK: \(decoded.location.name) \(decoded.current.temp_c)°C")
            
            return WeatherData(
                city: decoded.location.name,
                currentC: decoded.current.temp_c,
                minC: decoded.current.temp_c,
                maxC: decoded.current.temp_c,
                lat: decoded.location.lat,
                lon: decoded.location.lon
            )
        } catch {
            throw WeatherServiceError.decodingFailed
        }
    }
}

private struct WeatherAPIComResponse: Codable {
    let location: Location
    let current: Current

    struct Location: Codable {
        let name: String
        let lat: Double
        let lon: Double
    }

    struct Current: Codable {
        let temp_c: Double
        let temp_f: Double
    }
}
