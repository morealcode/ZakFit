//
//  RootView.swift
//  zakfit-app
//
//  Created by morealcode on 09/12/2026.
//

import SwiftUI

@main
@MainActor
struct ZakFitApp: App {
    @State private var session: SessionStore

    private let isUITesting: Bool

    init() {
        let uiTesting = ProcessInfo.processInfo.arguments.contains("-ui-testing")
        isUITesting = uiTesting
        _session = State(
            initialValue: uiTesting ? .previewConnecte : SessionStore()
        )
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)
                .task {
                    guard !isUITesting else { return }
                    await session.restaurerSession()
                }
        }
    }
}
