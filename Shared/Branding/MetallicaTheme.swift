// MetallicaTheme.swift
// Copyright (c) 2026 Insoc

import SwiftUI

enum MetallicaTheme {

    static let background = Color(red: 0.047, green: 0.039, blue: 0.031)
    static let surface = Color(red: 0.102, green: 0.086, blue: 0.078)
    static let surfaceElevated = Color(red: 0.149, green: 0.125, blue: 0.110)

    static let bone = Color(red: 0.957, green: 0.929, blue: 0.878)
    static let smoke = Color(red: 0.659, green: 0.627, blue: 0.596)

    static let fireRed = Color(red: 0.910, green: 0.208, blue: 0.102)
    static let ember = Color(red: 0.741, green: 0.118, blue: 0.071)
    static let amber = Color(red: 1.0, green: 0.667, blue: 0.102)

    static let ink = Color.black

    static let display: Font = .system(.largeTitle, design: .serif, weight: .bold)
    static let headline: Font = .system(.title2, design: .serif, weight: .semibold)
    static let mono: Font = .system(.body, design: .monospaced)
}
