// TourStop.swift
// Copyright (c) 2026 Insoc

import Foundation

struct TourStop: Sendable, Identifiable, Hashable, Codable {

    // MARK: Internal

    let id: String
    let date: Date
    let city: String
    let venue: String

    var displayDate: String {
        TourStop.dateFormatter.string(from: date)
    }

    // MARK: Private

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter
    }()
}
