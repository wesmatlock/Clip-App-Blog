// MerchCatalog.swift
// Copyright (c) 2026 Insoc

import Foundation

enum MerchCatalog {

    static let tourStops: [TourStop] = {
        let calendar = Calendar(identifier: .gregorian)
        func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: year, month: month, day: day)) ?? .now
        }
        return [
            TourStop(
                id: "2026-08-14-msg",
                date: date(2026, 8, 14),
                city: "New York, NY",
                venue: "Madison Square Garden"
            ),
            TourStop(
                id: "2026-08-17-fenway",
                date: date(2026, 8, 17),
                city: "Boston, MA",
                venue: "Fenway Park"
            ),
            TourStop(
                id: "2026-08-22-soldier",
                date: date(2026, 8, 22),
                city: "Chicago, IL",
                venue: "Soldier Field"
            )
        ]
    }()

    static let shirts: [Shirt] = [
        Shirt(
            id: "72-seasons-tour",
            name: "72 Seasons Tour Tee",
            blurb: "Album art front, full tour dates back.",
            priceCents: 4500,
            availableSizes: [.small, .medium, .large, .xlarge, .xxlarge],
            assetName: "shirt-72-seasons"
        ),
        Shirt(
            id: "ride-the-lightning-vintage",
            name: "Ride the Lightning Vintage Tee",
            blurb: "1984 art, washed black cotton, soft hand.",
            priceCents: 4000,
            availableSizes: [.medium, .large, .xlarge],
            assetName: "shirt-ride-lightning"
        ),
        Shirt(
            id: "master-of-puppets-glow",
            name: "Master of Puppets Glow Tee",
            blurb: "Glow-in-the-dark cross design.",
            priceCents: 5000,
            availableSizes: [.small, .medium, .large, .xlarge],
            assetName: "shirt-master-puppets"
        )
    ]

    static func tourStop(id: String) -> TourStop? {
        tourStops.first { $0.id == id }
    }

    static func shirt(id: String) -> Shirt? {
        shirts.first { $0.id == id }
    }
}
