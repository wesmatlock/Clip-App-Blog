// ClipRootView.swift
// Copyright (c) 2026 Insoc

import SwiftUI

struct ClipRootView: View {

    // MARK: Internal

    let invocation: InvocationContext

    var body: some View {
        NavigationStack(path: $path) {
            content
                .navigationTitle("Tour Merch")
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(MetallicaTheme.background, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbarColorScheme(.dark, for: .navigationBar)
                .navigationDestination(for: Order.self) { order in
                    CheckoutView(order: order)
                        .toolbarBackground(MetallicaTheme.background, for: .navigationBar)
                        .toolbarBackground(.visible, for: .navigationBar)
                        .toolbarColorScheme(.dark, for: .navigationBar)
                }
        }
        .tint(MetallicaTheme.fireRed)
    }

    // MARK: Private

    @State private var path: [Order] = []

    @ViewBuilder
    private var content: some View {
        if
            let shirt = invocation.resolvedShirt ?? MerchCatalog.shirts.first,
            let tourStop = invocation.resolvedStop ?? MerchCatalog.tourStops.first {
            ShirtDetailView(shirt: shirt, tourStop: tourStop) { order in
                path.append(order)
            }
        } else {
            ContentUnavailableView(
                "No merch available",
                systemImage: "tshirt",
                description: Text("Please check back at the next show.")
            )
            .background(MetallicaTheme.background)
        }
    }
}
