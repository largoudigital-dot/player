import SwiftUI

struct MainView: View {
    @ObservedObject var castingManager = CastingManager.shared
    @ObservedObject var adManager = MockAdMobManager.shared
    
    // UI state controllers
    @State private var searchQuery: String = ""
    @State private var selectedURL: URL? = nil
    @State private var showBrowser = false
    @State private var showCastingSheet = false
    
    // Bookmark grid links
    let bookmarks = [
        (name: "YouTube", url: "https://www.youtube.com", icon: "play.rectangle.fill", color: Color.red),
        (name: "Twitch", url: "https://m.twitch.tv", icon: "gamecontroller.fill", color: Color.purple),
        (name: "Vimeo", url: "https://vimeo.com", icon: "video.fill", color: Color.blue),
        (name: "Live Soccer", url: "https://www.reddit.com/r/soccer", icon: "sportscourt.fill", color: Color.green),
        (name: "Free Movies", url: "https://archive.org/details/feature_films", icon: "film.fill", color: Color.orange),
        (name: "Anime Streams", url: "https://www.crunchyroll.com", icon: "sparkles", color: Color.pink)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background deep dark space gradient
                Theme.backgroundGradient
                    .ignoresSafeArea()
                    .onTapGesture {
                        hideKeyboard()
                    }
                
                // Neon glow blobs
                VStack {
                    HStack {
                        Circle()
                            .fill(Theme.accent.opacity(0.12))
                            .frame(width: 250, height: 250)
                            .blur(radius: 80)
                        Spacer()
                    }
                    Spacer()
                    HStack {
                        Spacer()
                        Circle()
                            .fill(Theme.secondaryAccent.opacity(0.1))
                            .frame(width: 300, height: 300)
                            .blur(radius: 90)
                    }
                }
                .ignoresSafeArea()
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 24) {
                        
                        // MARK: - Header Logo Row
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("CASTFLOW")
                                    .font(.system(size: 26, weight: .black, design: .rounded))
                                    .foregroundStyle(Theme.brandGradient)
                                    .tracking(2)
                                
                                Text("Smart TV Web Media Streaming")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(Theme.textSecondary)
                            }
                            
                            Spacer()
                            
                            // Ad Block Badge button
                            Button(action: {
                                if !adManager.isAdBlockerActive {
                                    adManager.presentRewardedAd()
                                }
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(adManager.isAdBlockerActive ? Color.yellow.opacity(0.15) : Color.white.opacity(0.08))
                                        .frame(width: 40, height: 40)
                                    
                                    Image(systemName: adManager.isAdBlockerActive ? "shield.fill" : "shield.slash.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(adManager.isAdBlockerActive ? .yellow : .white.opacity(0.9))
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                        
                        // MARK: - Search Launcher / Address URL Field
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(Theme.textSecondary)
                                
                                TextField("Enter URL or search keyword", text: $searchQuery, onCommit: {
                                    launchCustomURL()
                                    hideKeyboard()
                                })
                                .keyboardType(.URL)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                                .foregroundColor(.white)
                                .font(.system(size: 14))
                                
                                if !searchQuery.isEmpty {
                                    Button(action: { searchQuery = "" }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.white.opacity(0.3))
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .glassCard(cornerRadius: 16)
                        }
                        .padding(.horizontal)
                        
                        // MARK: - Bookmarks Grid
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Quick Links")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 14) {
                                ForEach(bookmarks, id: \.name) { b in
                                    Button(action: {
                                        selectedURL = URL(string: b.url)
                                        showBrowser = true
                                    }) {
                                        VStack(spacing: 10) {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(b.color.opacity(0.15))
                                                    .frame(width: 46, height: 46)
                                                
                                                Image(systemName: b.icon)
                                                    .font(.title3)
                                                    .foregroundColor(b.color)
                                            }
                                            
                                            Text(b.name)
                                                .font(.system(size: 12, weight: .medium))
                                                .foregroundColor(.white)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .glassCard(cornerRadius: 16)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // MARK: - Central Homepage Clean Scan Trigger (Radar Visual Only)
                        VStack(spacing: 14) {
                            Text("TV Casting Screen")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Button(action: {
                                triggerDiscovery()
                            }) {
                                ZStack {
                                    // Styled static rings
                                    Circle()
                                        .stroke(Theme.cyberCyan.opacity(0.08), lineWidth: 1)
                                        .frame(width: 150, height: 150)
                                    Circle()
                                        .stroke(Theme.cyberCyan.opacity(0.18), lineWidth: 1)
                                        .frame(width: 100, height: 100)
                                    
                                    // Central scanner glowing trigger
                                    ZStack {
                                        Circle()
                                            .fill(Theme.brandGradient)
                                            .frame(width: 60, height: 60)
                                            .shadow(color: Theme.accent.opacity(0.4), radius: 8)
                                        
                                        VStack(spacing: 2) {
                                            Image(systemName: "tv.and.mediabox")
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundColor(.white)
                                            
                                            Text("SCAN")
                                                .font(.system(size: 7, weight: .black))
                                                .foregroundColor(.white)
                                                .tracking(1)
                                        }
                                    }
                                }
                            }
                            .frame(height: 160)
                            
                            Text("Tap SCAN to discover active Wi-Fi Screens")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.textMuted)
                        }
                        .padding(.top, 10)
                        
                        // Spacer placeholder for bottom scrolling room
                        Spacer()
                            .frame(height: 120)
                    }
                }
                
                // MARK: - AdMob Static Banner Bottom spot
                VStack {
                    Spacer()
                    
                    VStack(spacing: 12) {
                        // Cast Controller Drawer popup
                        if castingManager.playbackState != .idle {
                            CastingDrawerWidget()
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        
                        // Static Banner Ad
                        MockBannerAdView()
                            .padding(.horizontal)
                            .padding(.bottom, 6)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showBrowser) {
                if let url = selectedURL {
                    BrowserView(initialURL: url)
                }
            }
            .sheet(isPresented: $showCastingSheet) {
                DeviceSelectorSheet(isPresented: $showCastingSheet)
            }
            .onChange(of: showBrowser) { newValue in
                if !newValue {
                    selectedURL = nil
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("RequestCastingPanel"))) { _ in
                // Intercept search request w launch sheet!
                triggerDiscovery()
            }
            
            // Full Screen Monetization Overlay triggers
            .fullScreenCover(isPresented: $adManager.showInterstitial) {
                MockInterstitialAdView(isPresented: $adManager.showInterstitial)
            }
            .fullScreenCover(isPresented: $adManager.showRewarded) {
                MockRewardedAdView(isPresented: $adManager.showRewarded)
            }
        }
    }
    
    private func triggerDiscovery() {
        showCastingSheet = true
    }
    
    private func launchCustomURL() {
        var urlString = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if !urlString.lowercased().hasPrefix("http://") && !urlString.lowercased().hasPrefix("https://") {
            if urlString.contains(".") && !urlString.contains(" ") {
                urlString = "https://" + urlString
            } else {
                let query = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                urlString = "https://www.google.com/search?q=" + query
            }
        }
        
        if let targetURL = URL(string: urlString) {
            selectedURL = targetURL
            showBrowser = true
            searchQuery = ""
        }
    }
}

// MARK: - Premium Modular Sheet Layout showing scanner w Real TVs (Fully Automated)
struct DeviceSelectorSheet: View {
    @ObservedObject var castingManager = CastingManager.shared
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            // Space background
            Theme.backgroundGradient.ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Grabber indicator
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)
                
                // Header Title
                HStack {
                    Text("Cast Discovery Center")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    if castingManager.isScanning {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Theme.cyberCyan))
                    } else {
                        Button(action: {
                            castingManager.startScanning()
                        }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Theme.cyberCyan)
                        }
                    }
                }
                .padding(.horizontal)
                
                // 1. Spinning Active Radar sweep (Automated)
                ZStack {
                    Circle()
                        .stroke(Theme.cyberCyan.opacity(0.08), lineWidth: 1)
                        .frame(width: 170, height: 170)
                    Circle()
                        .stroke(Theme.cyberCyan.opacity(0.16), lineWidth: 1)
                        .frame(width: 110, height: 110)
                    
                    if castingManager.isScanning {
                        RadarWaveView()
                            .frame(width: 170, height: 170)
                    }
                    
                    ZStack {
                        Circle()
                            .fill(Theme.accent.opacity(0.18))
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: "tv.and.mediabox")
                            .font(.system(size: 20))
                            .foregroundColor(Theme.cyberCyan)
                            .shadow(color: Theme.cyberCyan.opacity(0.5), radius: 6)
                    }
                }
                .frame(height: 170)
                
                // 2. Discovered real screens list (Automated)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Discovered Smart TVs on Wi-Fi")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Theme.textSecondary)
                        .padding(.horizontal)
                    
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 12) {
                            if castingManager.discoveredDevices.isEmpty {
                                VStack(spacing: 14) {
                                    VStack(spacing: 10) {
                                        HStack {
                                            Spacer()
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: Theme.cyberCyan))
                                            Spacer()
                                        }
                                        .padding(.top, 10)
                                        
                                        Text("Searching for real TVs on local Wi-Fi...")
                                            .font(.caption)
                                            .foregroundColor(Theme.textMuted)
                                    }
                                    .padding(.bottom, 6)
                                    
                                    // Highly robust native AirPlay backup trigger
                                    HStack(spacing: 10) {
                                        Image(systemName: "airplayvideo")
                                            .font(.system(size: 15))
                                            .foregroundColor(.white)
                                        Text("Connect TV Natively via iOS Panel 📺")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 12)
                                    .background(Theme.brandGradient)
                                    .cornerRadius(20)
                                    .shadow(color: Theme.accent.opacity(0.35), radius: 6, x: 0, y: 3)
                                    .overlay(
                                        AirPlayRoutePicker(isInvisible: true)
                                    )
                                }
                                .padding()
                            } else {
                                // Real discovered screens listed automatically!
                                ForEach(castingManager.discoveredDevices) { device in
                                    HStack(spacing: 14) {
                                        ZStack {
                                            Circle()
                                                .fill(castingManager.connectedDevice == device ? Theme.activeGreen.opacity(0.2) : Color.white.opacity(0.05))
                                                .frame(width: 38, height: 38)
                                            
                                            Image(systemName: device.type.icon)
                                                .font(.system(size: 16))
                                                .foregroundColor(castingManager.connectedDevice == device ? Theme.activeGreen : .white.opacity(0.8))
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(device.name)
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundColor(.white)
                                            Text("\(device.type.rawValue) • Connected Wi-Fi Network")
                                                .font(.system(size: 10))
                                                .foregroundColor(Theme.textSecondary)
                                        }
                                        Spacer()
                                        
                                        Image(systemName: "airplayvideo")
                                            .font(.system(size: 14))
                                            .foregroundColor(Theme.cyberCyan)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                    .glassCard(cornerRadius: 16)
                                    .contentShape(Rectangle())
                                    .overlay(
                                        Group {
                                            if device.type == .appleTV {
                                                AirPlayRoutePicker(isInvisible: true) {
                                                    castingManager.connect(to: device)
                                                    isPresented = false
                                                }
                                            }
                                        }
                                    )
                                    .onTapGesture {
                                        if device.type != .appleTV {
                                            castingManager.connect(to: device)
                                            isPresented = false
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Help description
                Text("CastFlow streams video formats natively using secure Apple hardware acceleration. Ensure your television is powered on and connected to the same Wi-Fi network.")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.textMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                    .padding(.top, 10)
                
                Spacer()
            }
        }
        .onAppear {
            // Automatically launch mDNS bonjour scans when sheet loads!
            castingManager.startScanning()
        }
    }
}

// MARK: - Circular Radar Swivel Sweep animation helper
struct RadarWaveView: View {
    @State private var isSpinning = false
    @State private var expandWave = false
    
    var body: some View {
        ZStack {
            // Expansion pulse
            Circle()
                .stroke(Theme.cyberCyan.opacity(0.4), lineWidth: 2)
                .scaleEffect(expandWave ? 1.0 : 0.1)
                .opacity(expandWave ? 0.0 : 0.8)
                .onAppear {
                    withAnimation(Animation.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                        expandWave = true
                    }
                }
            
            // Rotating needle Sweep
            Circle()
                .fill(
                    AngularGradient(
                        gradient: Gradient(colors: [Theme.cyberCyan.opacity(0.4), Color.clear]),
                        center: .center,
                        angle: .degrees(0)
                    )
                )
                .rotationEffect(.degrees(isSpinning ? 360 : 0))
                .onAppear {
                    withAnimation(Animation.linear(duration: 4.0).repeatForever(autoreverses: false)) {
                        isSpinning = true
                    }
                }
        }
    }
}

// MARK: - Casting Remote Controller bottom drawer widget
struct CastingDrawerWidget: View {
    @ObservedObject var castingManager = CastingManager.shared
    
    var body: some View {
        VStack(spacing: 12) {
            // Header title
            HStack {
                ZStack {
                    Circle()
                        .fill(Theme.activeGreen.opacity(0.15))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "airplayvideo")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.activeGreen)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(castingManager.currentMediaTitle.isEmpty ? "Casting Stream Media" : castingManager.currentMediaTitle)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    Text("Casting to Connected Screen")
                        .font(.system(size: 10))
                        .foregroundColor(Theme.textSecondary)
                }
                
                Spacer()
                
                // Stop/Disconnect Cast
                Button(action: {
                    castingManager.disconnect()
                }) {
                    Image(systemName: "square.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.red.opacity(0.8))
                        .clipShape(Circle())
                }
            }
            
            // Playback controls row
            HStack(spacing: 20) {
                // Time elapsed
                Text(timeString(time: castingManager.playbackTime))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(Theme.textSecondary)
                
                // Dynamic Scrubber Slider
                Slider(
                    value: Binding(
                        get: { castingManager.playbackProgress },
                        set: { newValue in
                            castingManager.seek(to: newValue)
                        }
                    ),
                    in: 0.0...1.0
                )
                .accentColor(Theme.accent)
                
                // Time remaining
                Text(timeString(time: castingManager.totalDuration))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(Theme.textSecondary)
                
                // Play / Pause button
                Button(action: {
                    castingManager.togglePlayPause()
                }) {
                    Image(systemName: castingManager.playbackState == .playing ? "pause.fill" : "play.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.black)
                        .padding(10)
                        .background(Color.white)
                        .clipShape(Circle())
                }
            }
            
            // Volume control row
            HStack {
                Image(systemName: "speaker.wave.1.fill")
                    .foregroundColor(Theme.textSecondary)
                    .font(.system(size: 11))
                
                Slider(value: $castingManager.volume, in: 0.0...1.0)
                    .accentColor(Theme.cyberCyan)
                
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(Theme.textSecondary)
                    .font(.system(size: 11))
            }
        }
        .padding(16)
        .glassCard(cornerRadius: 22)
        .padding(.horizontal)
        .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: -4)
    }
    
    private func timeString(time: TimeInterval) -> String {
        let mins = Int(time) / 60
        let secs = Int(time) % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
