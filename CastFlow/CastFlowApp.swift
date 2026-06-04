//
//  CastFlowApp.swift
//  CastFlow
//
//  Created by Largou on 31.05.26.
//

import SwiftUI
import AVFoundation

@main
struct CastFlowApp: App {
    init() {
        // Ensure sound plays even if phone is on silent mode
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("CastFlowApp: Failed to set audio session category.")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
