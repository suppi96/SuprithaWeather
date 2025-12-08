//  Author: Supritha Sreekanth (991595041)
//  ContentView.swift
//  WeatherApp2Supritha
//
//  Created by user288764 on 12/8/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject var viewModel: WeatherViewModel
    
    private let studentName = "Supritha Sreekanth"
    private let studentNumber = "991595041"

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack {
                    TextField("Enter city (e.g., Toronto)", text: $viewModel.city)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.words)
                        .disableAutocorrection(true)

                    Button("Submit") { viewModel.submit() }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isLoading)
                }

                if viewModel.isLoading {
                    ProgressView("Fetching weather…")
                }

                if let err = viewModel.errorMessage {
                    Text(err)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                if let w = viewModel.weather {
                    VStack(alignment: .leading, spacing: 8) {
                        row(label: "City:", value: w.city)
                        row(label: "Current °C:", value: String(format: "%.1f", w.currentC))
                        row(label: "Min / Max °C:", value: String(format: "%.1f / %.1f", w.minC, w.maxC))
                        row(label: "Lat / Lon:", value: String(format: "%.4f, %.4f", w.lat, w.lon))
                    }
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                } else if !viewModel.isLoading {
                    ContentPlaceholder()
                }

                Spacer()

                VStack(spacing: 4) {
                    Divider()
                    Text("\(studentName) – \(studentNumber)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .navigationTitle("Weather")
        }
    }

    @ViewBuilder
    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label).fontWeight(.semibold)
            Spacer()
            Text(value)
        }
    }
}

private struct ContentPlaceholder: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "cloud.sun")
                .font(.system(size: 48))
            Text("Enter a city and tap Submit")
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 24)
    }
}

#Preview {
    ContentView(viewModel: WeatherViewModel())
}
