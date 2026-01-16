//
//  LailemeApp.swift
//  Laileme
//
//  Created by ByteDance on 2026/1/16.
//

import SwiftUI

@main
struct LailemeApp: App {
    @StateObject private var authService = AuthService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
        }
    }
}
