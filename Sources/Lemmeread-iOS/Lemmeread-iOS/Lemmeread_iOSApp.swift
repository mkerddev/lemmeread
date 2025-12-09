//
//  Lemmeread_iOSApp.swift
//  Lemmeread-iOS
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import SwiftUI

@main
struct Lemmeread_iOSApp: App {
    @State private var sharedURL: URL?
    @StateObject private var appViewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ZStack(alignment: .top) {
                ContentView(sharedURL: $sharedURL)
                    .environmentObject(appViewModel)

                // Offline banner
                if !appViewModel.isOnline {
                    OfflineBannerView()
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .onOpenURL { url in
                // Handle incoming URL from share sheet
                if let youtubeURL = ShareSheetHandler.extractYouTubeURL(url) {
                    if appViewModel.isOnline {
                        sharedURL = youtubeURL
                    } else {
                        appViewModel.showError("Cannot share while offline. Please check your internet connection.")
                    }
                }
            }
        }
    }
}
