// Shirt.swift
// Copyright (c) 2026 Insoc

import Foundation

struct Shirt: Sendable, Identifiable, Hashable, Codable {

    // MARK: Internal

    enum Size: String, Sendable, CaseIterable, Codable, Identifiable {
        case small = "S"
        case medium = "M"
        case large = "L"
        case xlarge = "XL"
        case xxlarge = "XXL"

        // MARK: Internal

        var id: String { rawValue }
    }

    let id: String
    let name: String
    let blurb: String
    let priceCents: Int
    let availableSizes: [Size]
    let assetName: String

    var priceFormatted: String {
        let dollars = Decimal(priceCents) / 100
        return Shirt.currencyFormatter.string(from: dollars as NSDecimalNumber) ?? "$\(priceCents / 100)"
    }

    // MARK: Private

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter
    }()

}
