//
//  audio_listenApp.swift
//  audio_listen
//
//  Created by Yann Baglin-Bunod on 2/24/26.
//

import SwiftUI

@main
struct audio_listenApp: App {
    private let overrides = LaunchOverrides.current

    init() {
        #if DEBUG
        FrameFixture.current?.seedPersistentState()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.ambientMotionEnabled, overrides.ambientMotionEnabled)
                .environment(\.soundEffectsEnabled, overrides.soundEffectsEnabled)
                .environment(\.clock, overrides.clock)
                .environment(\.scrollRestGrid, overrides.scrollRestGrid)
                .handednessFromSettings()
                .persistentSystemOverlays(overrides.homeIndicatorHidden ? .hidden : .automatic)
                #if os(iOS)
                .background { if overrides.showsTouches { TouchIndicatorInstaller() } }
                #endif
                #if os(macOS)
                .frame(minWidth: 720, minHeight: 560)
                #endif
        }
        #if os(macOS)
        .windowResizability(.contentMinSize)
        #endif
    }
}
