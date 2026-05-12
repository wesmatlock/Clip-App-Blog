// SharedOrderStore.swift
// Copyright (c) 2026 Insoc

import Foundation

actor SharedOrderStore {

    // MARK: Lifecycle

    init(suiteName: String = SharedOrderStore.appGroup) {
        guard let suite = UserDefaults(suiteName: suiteName) else {
            // App Group entitlement misconfigured.
            fatalError("App Group '\(suiteName)' unavailable — verify both targets have the App Group capability enabled.")
        }
        self.defaults = suite
    }

    // MARK: Internal

    static let appGroup = "group.net.insoc.tourmerch"
    static let shared = SharedOrderStore()

    func allOrders() -> [Order] {
        guard let data = defaults.data(forKey: Self.ordersKey) else { return [] }
        return (try? decoder.decode([Order].self, from: data)) ?? []
    }

    func record(_ order: Order) throws {
        var orders = allOrders()
        orders.append(order)
        let data = try encoder.encode(orders)
        defaults.set(data, forKey: Self.ordersKey)
    }

    func clear() {
        defaults.removeObject(forKey: Self.ordersKey)
    }

    // MARK: Private

    private static let ordersKey = "tourmerch.orders.v1"

    private let defaults: UserDefaults
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

}
