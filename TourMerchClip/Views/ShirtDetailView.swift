// ShirtDetailView.swift
// Copyright (c) 2026 Insoc

import SwiftUI

@MainActor
@Observable
final class CheckoutViewModel {

    // MARK: Lifecycle

    init(shirt: Shirt, tourStop: TourStop) {
        self.shirt = shirt
        self.tourStop = tourStop
        self.selectedSize = shirt.availableSizes.first ?? .medium
    }

    // MARK: Internal

    enum Phase: Equatable {
        case idle
        case paying
        case failed(String)
    }

    let shirt: Shirt
    let tourStop: TourStop
    var selectedSize: Shirt.Size
    var phase: Phase = .idle

    func buy() async -> Order? {
        phase = .paying
        let pending = ApplePayHandler.PendingOrder(
            shirtName: shirt.name,
            priceCents: shirt.priceCents
        )
        let result = await payment.presentPayment(for: pending)
        switch result {
        case .success:
            let order = Order(
                tourStop: tourStop,
                shirt: shirt,
                size: selectedSize,
                paidCents: shirt.priceCents
            )
            do {
                try await SharedOrderStore.shared.record(order)
                phase = .idle
                return order
            } catch {
                phase = .failed("Payment captured but the receipt could not be saved.")
                return nil
            }
        case .userCancelled:
            phase = .idle
            return nil
        case .failed(let message):
            phase = .failed(message)
            return nil
        }
    }

    // MARK: Private

    private let payment = ApplePayHandler()

}

struct ShirtDetailView: View {

    // MARK: Lifecycle

    init(
        shirt: Shirt,
        tourStop: TourStop,
        onOrderPlaced: @escaping (Order) -> Void
    ) {
        _viewModel = State(initialValue: CheckoutViewModel(shirt: shirt, tourStop: tourStop))
        self.onOrderPlaced = onOrderPlaced
    }

    // MARK: Internal

    let onOrderPlaced: (Order) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                shirtArtwork
                shirtInfo
                tourStopPill
                sizePicker
                buyButton
                if case .failed(let message) = viewModel.phase {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(MetallicaTheme.amber)
                }
            }
            .padding()
        }
        .background(MetallicaTheme.background.ignoresSafeArea())
    }

    // MARK: Private

    @State private var viewModel: CheckoutViewModel

    private var shirtArtwork: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(MetallicaTheme.surface)

            // SF Symbol fallback
            Image(systemName: "tshirt.fill")
                .font(.system(size: 110, weight: .regular))
                .foregroundStyle(
                    LinearGradient(
                        colors: [MetallicaTheme.fireRed, MetallicaTheme.ember],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Real asset overlays the fallback when present.
            Image(viewModel.shirt.assetName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .padding()
        }
        .frame(height: 280)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(MetallicaTheme.fireRed.opacity(0.25), lineWidth: 1)
        }
    }

    private var shirtInfo: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(viewModel.shirt.name)
                .font(MetallicaTheme.headline)
                .foregroundStyle(MetallicaTheme.bone)
            Text(viewModel.shirt.blurb)
                .foregroundStyle(MetallicaTheme.smoke)
            Text(viewModel.shirt.priceFormatted)
                .font(.system(.title, design: .serif, weight: .bold))
                .foregroundStyle(MetallicaTheme.fireRed)
                .padding(.top, 4)
        }
    }

    private var tourStopPill: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "calendar")
                .font(.title3)
                .foregroundStyle(MetallicaTheme.amber)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.tourStop.displayDate)
                    .font(MetallicaTheme.mono)
                    .foregroundStyle(MetallicaTheme.bone)
                Text(viewModel.tourStop.venue)
                    .font(MetallicaTheme.mono)
                    .foregroundStyle(MetallicaTheme.smoke)
            }
            Spacer()
        }
        .padding(14)
        .background(MetallicaTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var sizePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Size")
                .font(.headline)
                .foregroundStyle(MetallicaTheme.bone)
            Picker("Size", selection: $viewModel.selectedSize) {
                ForEach(viewModel.shirt.availableSizes) { size in
                    Text(size.rawValue).tag(size)
                }
            }
            .pickerStyle(.segmented)
            .tint(MetallicaTheme.fireRed)
        }
    }

    private var buyButton: some View {
        Button {
            Task {
                if let order = await viewModel.buy() {
                    onOrderPlaced(order)
                }
            }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(MetallicaTheme.bone)

                if viewModel.phase == .paying {
                    ProgressView()
                        .tint(MetallicaTheme.ink)
                } else {
                    Label("Buy with Apple Pay", systemImage: "applelogo")
                        .font(.headline)
                        .foregroundStyle(MetallicaTheme.ink)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 52)
        }
        .buttonStyle(.plain)
        .disabled(viewModel.phase == .paying)
    }
}
