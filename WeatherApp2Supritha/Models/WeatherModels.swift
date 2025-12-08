// Author: Supritha Sreekanth (991595041)
//  WeatherModels.swift
//  WeatherApp2Supritha
//
//  Created by user288764 on 12/8/25.
//

import Foundation
struct WeatherAPIResponse: Codable {
    let name: String
    let coord: Coord
    let main: Main
    
    struct Coord: Codable {
        let lon: Double
        let lat: Double
    }
    
    struct Main: Codable {
        let temp: Double
        let temp_min: Double
        let temp_max: Double
    }
}

struct WeatherData: Codable, Equatable {
    let city: String
    let currentC: Double
    let minC: Double
    let maxC: Double
    let lat: Double
    let lon: Double
}

