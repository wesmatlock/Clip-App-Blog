// Order.swift
// Copyright (c) 2026 Insoc

import Foundation

struct Order: Sendable, Identifiable, Hashable, Codable {

    // MARK: Lifecycle

    init(
        id: UUID = UUID(),
        placedAt: Date = .now,
        tourStop: TourStop,
        shirt: Shirt,
        size: Shirt.Size,
        paidCents: Int
    ) {
        self.id = id
        self.placedAt = placedAt
        self.tourStop = tourStop
        self.shirt = shirt
        self.size = size
        self.paidCents = paidCents
    }

    // MARK: Internal

    let id: UUID
    let placedAt: Date
    let tourStop: TourStop
    let shirt: Shirt
    let size: Shirt.Size
    let paidCents: Int

    var paidFormatted: String {
        let dollars = Decimal(paidCents) / 100
        return Order.currencyFormatter.string(from: dollars as NSDecimalNumber) ?? "$\(paidCents / 100)"
    }

    // MARK: Private

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter
    }()
}
