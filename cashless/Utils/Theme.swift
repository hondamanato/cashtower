import SwiftUI
import UIKit

enum Theme {
    // Primary Colors
    static let primary = Color.accentColor
    static let primaryDark = Color(red: 0.022, green: 0.588, blue: 0.412)
    static let primaryLight = Color(red: 0.820, green: 0.980, blue: 0.898)

    // Background Colors
    static let background = Color(UIColor.systemBackground)
    static let secondaryBackground = Color(UIColor.secondarySystemBackground)
    static let tertiaryBackground = Color(UIColor.tertiarySystemBackground)

    // Text Colors
    static let textPrimary = Color(UIColor.label)
    static let textSecondary = Color(UIColor.secondaryLabel)
    static let textTertiary = Color(UIColor.tertiaryLabel)

    // Category Colors
    static let categoryColors: [Color] = [
        Color(red: 0.063, green: 0.725, blue: 0.506),  // Emerald
        Color(red: 0.235, green: 0.478, blue: 0.847),  // Blue
        Color(red: 0.957, green: 0.263, blue: 0.212),  // Red
        Color(red: 1.000, green: 0.596, blue: 0.000),  // Orange
        Color(red: 0.612, green: 0.153, blue: 0.690),  // Purple
        Color(red: 0.961, green: 0.761, blue: 0.067),  // Yellow
        Color(red: 0.000, green: 0.737, blue: 0.831),  // Cyan
        Color(red: 0.914, green: 0.263, blue: 0.576),  // Pink
    ]
}
