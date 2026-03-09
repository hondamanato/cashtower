//
//  cashlessApp.swift
//  cashless
//
//  Created by 本多真翔 on 2026/03/09.
//

import SwiftUI

@main
struct cashlessApp: App {
    @StateObject private var authService: AuthService

    init() {
        FirebaseManager.shared.configure()
        // Firebase初期化後にAuthServiceを作成
        _authService = StateObject(wrappedValue: AuthService.shared)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authService)
        }
    }
}
