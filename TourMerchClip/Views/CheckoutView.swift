// CheckoutView.swift
// Copyright (c) 2026 Insoc

import StoreKit
import SwiftUI

struct CheckoutView: View {

    // MARK: Internal

    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundStyle(MetallicaTheme.fireRed)

            VStack(alignment: .leading, spacing: 6) {
                Text("Order Confirmed")
                    .font(MetallicaTheme.headline)
                    .foregroundStyle(MetallicaTheme.bone)
                Text("Bring this screen to the merch booth.")
                    .foregroundStyle(MetallicaTheme.smoke)
            }

            receiptCard

            installPrompt

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(MetallicaTheme.background.ignoresSafeArea())
        .navigationTitle("Receipt")
        .navigationBarTitleDisplayMode(.inline)
        .appStoreOverlay(isPresented: $showStoreOverlay) {
            // TODO: Replace "0000000000" with the parent app's real App Store
            SKOverlay.AppConfiguration(appIdentifier: "0000000000", position: .bottom)
        }
    }

    // MARK: Private

    @State private var showStoreOverlay = false

    private var receiptCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            row(label: "Item", value: order.shirt.name)
            row(label: "Size", value: order.size.rawValue)
            row(label: "Show", value: "\(order.tourStop.displayDate) · \(order.tourStop.venue)")
            row(label: "Total", value: order.paidFormatted, valueColor: MetallicaTheme.fireRed)
            row(label: "Order", value: order.id.uuidString.prefix(8).uppercased() + "…")
        }
        .padding()
        .background(MetallicaTheme.surface)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(MetallicaTheme.fireRed.opacity(0.25))
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var installPrompt: some View {
        Button {
            showStoreOverlay = true
        } label: {
            HStack {
                Image(systemName: "square.and.arrow.down")
                    .foregroundStyle(MetallicaTheme.amber)
                Text("Install the full app to see all your orders")
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(MetallicaTheme.bone)
            }
            .font(.subheadline)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(MetallicaTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private func row<S: StringProtocol>(
        label: String,
        value: S,
        valueColor: Color = MetallicaTheme.bone
    )
        -> some View {
        HStack {
            Text(label)
                .font(MetallicaTheme.mono)
                .foregroundStyle(MetallicaTheme.smoke)
            Spacer()
            Text(value)
                .font(MetallicaTheme.mono)
                .foregroundStyle(valueColor)
        }
    }
}
