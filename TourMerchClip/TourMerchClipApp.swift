// TourMerchClipApp.swift
// Copyright (c) 2026 Insoc

import SwiftUI

@main
struct TourMerchClipApp: App {

    // MARK: Internal

    var body: some Scene {
        WindowGroup {
            ClipRootView(invocation: invocation)
                .preferredColorScheme(.dark)
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                    invocation = InvocationContext(url: activity.webpageURL)
                }
        }
    }

    // MARK: Private

    @State private var invocation = InvocationContext()

}
