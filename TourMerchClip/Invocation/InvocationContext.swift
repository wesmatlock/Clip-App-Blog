// InvocationContext.swift
// Copyright (c) 2026 Insoc

import Foundation

struct InvocationContext: Sendable, Equatable {

    // MARK: Lifecycle

    init(tourStopID: String? = nil, shirtID: String? = nil) {
        self.tourStopID = tourStopID
        self.shirtID = shirtID
    }

    init(url: URL?) {
        guard
            let url,
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        else { return }

        for item in components.queryItems ?? [] {
            switch item.name {
            case "show": tourStopID = item.value
            case "shirt": shirtID = item.value
            default: continue
            }
        }
    }

    // MARK: Internal

    var tourStopID: String?
    var shirtID: String?

    var resolvedStop: TourStop? {
        tourStopID.flatMap(MerchCatalog.tourStop)
    }

    var resolvedShirt: Shirt? {
        shirtID.flatMap(MerchCatalog.shirt)
    }

    var isFullyResolved: Bool {
        resolvedStop != nil && resolvedShirt != nil
    }
}
