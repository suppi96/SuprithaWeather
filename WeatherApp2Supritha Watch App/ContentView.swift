//
//  ContentView.swift
//  WeatherApp2Supritha Watch App
//
//  Created by user288764 on 12/8/25.
//

import SwiftUI

struct WatchContentView: View {
    @StateObject var viewModel: WeatherViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let w = viewModel.weather {
                Text(w.city)
                    .font(.headline)
                    .lineLimit(1)

                HStack {
                    Text("Now")
                    Spacer()
                    Text(String(format: "%.0f℃", w.currentC))
                        .font(.title3)
                        .bold()
                }
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "applewatch")
                    Text("Open the iPhone app\nto sync weather")
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
    }
}

#Preview {
    WatchContentView(viewModel: WeatherViewModel())
}
