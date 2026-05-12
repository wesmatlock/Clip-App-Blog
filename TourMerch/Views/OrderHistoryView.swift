// OrderHistoryView.swift
// Copyright (c) 2026 Insoc

import SwiftUI

@MainActor
@Observable
final class OrderHistoryViewModel {
    var orders: [Order] = []

    func load() async {
        orders = await SharedOrderStore.shared.allOrders()
            .sorted { $0.placedAt > $1.placedAt }
    }
}

struct OrderHistoryView: View {

    // MARK: Internal

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.orders.isEmpty {
                    ContentUnavailableView(
                        "No orders yet",
                        systemImage: "scroll",
                        description: Text("Scan an App Clip Code at the merch booth to place an order.")
                    )
                } else {
                    List(viewModel.orders) { order in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(order.shirt.name)
                                .font(.headline)
                                .foregroundStyle(MetallicaTheme.bone)
                            HStack(spacing: 8) {
                                Text(order.size.rawValue)
                                    .font(MetallicaTheme.mono)
                                    .foregroundStyle(MetallicaTheme.bone)
                                Text("·")
                                    .foregroundStyle(MetallicaTheme.smoke)
                                Text(order.paidFormatted)
                                    .font(MetallicaTheme.mono)
                                    .foregroundStyle(MetallicaTheme.fireRed)
                            }
                            Text("\(order.tourStop.displayDate) · \(order.tourStop.venue)")
                                .font(.caption)
                                .foregroundStyle(MetallicaTheme.smoke)
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(MetallicaTheme.surface)
                    }
                    .scrollContentBackground(.hidden)
                    .background(MetallicaTheme.background)
                }
            }
            .background(MetallicaTheme.background)
            .navigationTitle("Orders")
            .toolbarBackground(MetallicaTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await viewModel.load() }
            .refreshable { await viewModel.load() }
        }
    }

    // MARK: Private

    @State private var viewModel = OrderHistoryViewModel()

}
