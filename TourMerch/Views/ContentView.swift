// ContentView.swift
// Copyright (c) 2026 Insoc

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            CatalogView()
                .tabItem { Label("Catalog", systemImage: "tshirt") }
            OrderHistoryView()
                .tabItem { Label("Orders", systemImage: "scroll") }
        }
        .tint(MetallicaTheme.fireRed)
    }
}

struct CatalogView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(MerchCatalog.tourStops) { stop in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(stop.venue)
                                .font(.headline)
                                .foregroundStyle(MetallicaTheme.bone)
                            Text("\(stop.displayDate) · \(stop.city)")
                                .font(MetallicaTheme.mono)
                                .foregroundStyle(MetallicaTheme.smoke)
                        }
                        .listRowBackground(MetallicaTheme.surface)
                    }
                } header: {
                    Text("Upcoming Shows")
                        .foregroundStyle(MetallicaTheme.amber)
                }
                Section {
                    ForEach(MerchCatalog.shirts) { shirt in
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(MetallicaTheme.surfaceElevated)
                                Image(systemName: "tshirt.fill")
                                    .foregroundStyle(MetallicaTheme.fireRed)
                                Image(shirt.assetName)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                            }
                            .frame(width: 60, height: 60)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(shirt.name)
                                    .font(.headline)
                                    .foregroundStyle(MetallicaTheme.bone)
                                Text(shirt.priceFormatted)
                                    .font(MetallicaTheme.mono)
                                    .foregroundStyle(MetallicaTheme.fireRed)
                            }
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(MetallicaTheme.surface)
                    }
                } header: {
                    Text("Merch")
                        .foregroundStyle(MetallicaTheme.amber)
                }
            }
            .scrollContentBackground(.hidden)
            .background(MetallicaTheme.background)
            .navigationTitle("Tour Merch")
            .toolbarBackground(MetallicaTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
