import Foundation
import Combine
import SwiftUI
import Network
import AVFoundation

// MARK: - Casting Device Model
struct CastingDevice: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let type: DeviceType
    let ipAddress: String
    
    enum DeviceType: String {
        case chromecast = "Chromecast"
        case appleTV = "Apple TV / Smart TV"
        case generic = "Smart TV Screen"
        
        var icon: String {
            switch self {
            case .chromecast: return "tv.and.mediabox"
            case .appleTV: return "airplayvideo"
            case .generic: return "tv"
            }
        }
    }
}

// MARK: - Casting Playback States
enum PlaybackState {
    case idle
    case buffering
    case playing
    case paused
}

// MARK: - Core Casting Engine Manager (Live NWBrowser mDNS Scanner)
class CastingManager: ObservableObject {
    static let shared = CastingManager()
    
    // Discovered Devices & States
    @Published var discoveredDevices: [CastingDevice] = []
    @Published var isScanning: Bool = false
    @Published var connectedDevice: CastingDevice? = nil
    
    // Playback Controller states
    @Published var playbackState: PlaybackState = .idle
    @Published var currentMediaURL: URL? = nil
    @Published var currentMediaTitle: String = ""
    @Published var volume: Double = 0.6 {
        didSet {
            player?.volume = Float(volume)
        }
    }
    @Published var playbackProgress: Double = 0.0
    @Published var playbackTime: TimeInterval = 0.0
    @Published var totalDuration: TimeInterval = 0.0
    
    // Apple Network mDNS Browser for discovery
    private var airPlayBrowser: NWBrowser?
    private var chromecastBrowser: NWBrowser?
    
    // Real Player for AirPlay casting
    private var player: AVPlayer?
    private var timeObserverToken: Any?
    private var statusObserver: NSKeyValueObservation?
    
    private init() {
        startScanning()
        setupAppLifecycleObservers()
    }
    
    // MARK: - Automated Local Wi-Fi Discovery (mDNS Bonjour Scanning)
    func startScanning() {
        guard !isScanning else { return }
        isScanning = true
        discoveredDevices.removeAll()
        
        // 1. Setup Bonjour browser for AirPlay compatible TVs
        let airPlayParams = NWParameters()
        let airPlayDescriptor = NWBrowser.Descriptor.bonjour(type: "_airplay._tcp", domain: nil)
        airPlayBrowser = NWBrowser(for: airPlayDescriptor, using: airPlayParams)
        
        airPlayBrowser?.browseResultsChangedHandler = { [weak self] results, changes in
            self?.updateDiscoveredDevices(results: results, type: .appleTV)
        }
        
        // 2. Setup Bonjour browser for Chromecast devices
        let castParams = NWParameters()
        let castDescriptor = NWBrowser.Descriptor.bonjour(type: "_googlecast._tcp", domain: nil)
        chromecastBrowser = NWBrowser(for: castDescriptor, using: castParams)
        
        chromecastBrowser?.browseResultsChangedHandler = { [weak self] results, changes in
            self?.updateDiscoveredDevices(results: results, type: .chromecast)
        }
        
        // Start Browsing
        airPlayBrowser?.start(queue: .main)
        chromecastBrowser?.start(queue: .main)
        
        // Stop scan after 8 seconds of active discovery to save battery
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) { [weak self] in
            self?.stopScanning()
        }
    }
    
    func stopScanning() {
        airPlayBrowser?.cancel()
        chromecastBrowser?.cancel()
        isScanning = false
    }
    
    private func updateDiscoveredDevices(results: Set<NWBrowser.Result>, type: CastingDevice.DeviceType) {
        for result in results {
            if case let .service(name: tvName, type: _, domain: _, interface: _) = result.endpoint {
                // Filter duplicates
                if !self.discoveredDevices.contains(where: { $0.name == tvName }) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        self.discoveredDevices.append(CastingDevice(
                            name: tvName,
                            type: type,
                            ipAddress: "Wi-Fi TV Screen"
                        ))
                    }
                }
            }
        }
    }
    
    // MARK: - Connection Handshake
    func connect(to device: CastingDevice) {
        disconnect()
        
        playbackState = .idle
        withAnimation(.easeInOut) {
            self.connectedDevice = device
        }
        NotificationCenter.default.post(name: NSNotification.Name("CastTriggered"), object: nil)
    }
    
    func disconnect() {
        removePlayerObservers()
        player?.pause()
        player = nil
        withAnimation {
            connectedDevice = nil
            playbackState = .idle
            currentMediaURL = nil
            playbackProgress = 0.0
            playbackTime = 0.0
            totalDuration = 0.0
        }
    }
    
    // MARK: - Cast Control Actions
    func castVideo(url: URL, title: String = "Web Video Stream") {
        currentMediaURL = url
        currentMediaTitle = title.isEmpty ? "Web Video Stream" : title
        playbackState = .buffering
        playbackProgress = 0.0
        playbackTime = 0.0
        totalDuration = 0.0
        
        let playerItem = AVPlayerItem(url: url)
        if player == nil {
            let newPlayer = AVPlayer(playerItem: playerItem)
            newPlayer.volume = Float(volume)
            self.player = newPlayer
        } else {
            player?.replaceCurrentItem(with: playerItem)
        }
        
        setupPlayerObservers()
        player?.play()
    }
    
    func togglePlayPause() {
        guard let player = player else { return }
        if player.rate > 0 {
            player.pause()
            playbackState = .paused
        } else {
            player.play()
            playbackState = .playing
        }
    }
    
    func seek(to progress: Double) {
        guard let player = player, let currentItem = player.currentItem else { return }
        let duration = CMTimeGetSeconds(currentItem.duration)
        if !duration.isNaN && duration > 0 {
            let targetTime = duration * max(0.0, min(1.0, progress))
            let cmTime = CMTime(seconds: targetTime, preferredTimescale: 1000)
            player.seek(to: cmTime) { [weak self] finished in
                if finished {
                    DispatchQueue.main.async {
                        self?.playbackProgress = progress
                        self?.playbackTime = targetTime
                    }
                }
            }
        }
    }
    
    // MARK: - Player Observers Setup
    private func setupPlayerObservers() {
        guard let player = player else { return }
        
        removePlayerObservers()
        
        // Track periodic time updates
        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self, let currentItem = player.currentItem else { return }
            
            let currentTime = CMTimeGetSeconds(time)
            let duration = CMTimeGetSeconds(currentItem.duration)
            
            self.playbackTime = currentTime.isNaN ? 0.0 : currentTime
            if !duration.isNaN && duration > 0 {
                self.totalDuration = duration
                self.playbackProgress = self.playbackTime / self.totalDuration
            }
        }
        
        // Observe player control status
        statusObserver = player.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self] player, _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch player.timeControlStatus {
                case .playing:
                    self.playbackState = .playing
                case .paused:
                    if self.playbackState != .idle {
                        self.playbackState = .paused
                    }
                case .waitingToPlayAtSpecifiedRate:
                    self.playbackState = .buffering
                @unknown default:
                    break
                }
            }
        }
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playerItemDidPlayToEnd),
            name: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem
        )
    }
    
    private func removePlayerObservers() {
        if let token = timeObserverToken {
            player?.removeTimeObserver(token)
            timeObserverToken = nil
        }
        statusObserver?.invalidate()
        statusObserver = nil
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)
    }
    
    @objc private func playerItemDidPlayToEnd() {
        DispatchQueue.main.async { [weak self] in
            self?.disconnect()
        }
    }
    
    private func setupAppLifecycleObservers() {
        #if canImport(UIKit)
        let center = NotificationCenter.default
        // Removed didEnterBackgroundNotification so AirPlay continues in the background
        center.addObserver(
            self,
            selector: #selector(handleAppExit),
            name: UIApplication.willTerminateNotification,
            object: nil
        )
        #endif
    }
    
    @objc private func handleAppExit() {
        DispatchQueue.main.async { [weak self] in
            self?.disconnect()
        }
    }
    
    deinit {
        removePlayerObservers()
        NotificationCenter.default.removeObserver(self)
    }
}
