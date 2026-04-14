//
//  SubtitleMaskApp.swift
//  SubtitleMask
//
//  Created by Claude on 2026-04-14.
//

import SwiftUI

@main
struct SubtitleMaskApp: App {
    @StateObject private var settingsService = SettingsService()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settingsService)
        }
    }
}
