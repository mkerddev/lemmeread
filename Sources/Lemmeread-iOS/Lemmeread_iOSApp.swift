//
//  Lemmeread_iOSApp.swift
//  Lemmeread-iOS
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import SwiftUI

// Note: @main is commented out to allow building as a library target for testing
// When building as an app bundle, this should be uncommented
// @main
struct Lemmeread_iOSApp: App {
    @State private var sharedURL: URL?
    
    var body: some Scene {
        WindowGroup {
            ContentView(sharedURL: $sharedURL)
                .onOpenURL { url in
                    // Handle incoming URL from share sheet
                    if let youtubeURL = ShareSheetHandler.extractYouTubeURL(url) {
                        sharedURL = youtubeURL
                    }
                }
        }
    }
}
