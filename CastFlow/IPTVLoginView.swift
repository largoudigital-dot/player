import SwiftUI

struct IPTVLoginView: View {
    @ObservedObject var manager = IPTVManager.shared
    
    @State private var loginMethod: Int = 0 // 0 = M3U, 1 = Xtream Codes
    
    // M3U Field
    @State private var playlistURL: String = ""
    
    // Xtream Fields
    @State private var serverURL: String = ""
    @State private var username: String = ""
    @State private var password: String = ""
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Header Logo
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Theme.accent.opacity(0.15))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "tv.badge.wifi")
                                .font(.system(size: 34))
                                .foregroundColor(Theme.cyberCyan)
                        }
                        .padding(.top, 40)
                        
                        Text("IPTV Player")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Bring Your Own Content")
                            .font(.subheadline)
                            .foregroundColor(Theme.textSecondary)
                    }
                    
                    // Disclaimer Box
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.yellow)
                            Text("Legal Disclaimer")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        
                        Text("This app acts strictly as an empty media player. We do not provide, host, or endorse any playlists, channels, or streaming content. You are solely responsible for ensuring you have the legal right to use the content you provide.")
                            .font(.system(size: 13))
                            .foregroundColor(Theme.textMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding()
                    .background(Color.yellow.opacity(0.1))
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.yellow.opacity(0.3), lineWidth: 1))
                    .padding(.horizontal)
                    
                    // Input Form
                    VStack(alignment: .leading, spacing: 16) {
                        
                        Picker("Login Method", selection: $loginMethod) {
                            Text("M3U Link").tag(0)
                            Text("Xtream Codes").tag(1)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .padding(.bottom, 8)
                        
                        if loginMethod == 0 {
                            // M3U Link Input
                            VStack(alignment: .leading, spacing: 8) {
                                Text("M3U Playlist URL")
                                    .font(.caption)
                                    .foregroundColor(Theme.textSecondary)
                                
                                HStack {
                                    Image(systemName: "link")
                                        .foregroundColor(Theme.textSecondary)
                                    
                                    TextField("https://example.com/playlist.m3u", text: $playlistURL)
                                        .keyboardType(.URL)
                                        .autocapitalization(.none)
                                        .disableAutocorrection(true)
                                        .foregroundColor(.white)
                                }
                                .padding()
                                .background(Color.white.opacity(0.08))
                                .cornerRadius(10)
                            }
                        } else {
                            // Xtream Codes Input
                            VStack(alignment: .leading, spacing: 12) {
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Server URL (Host:Port)")
                                        .font(.caption)
                                        .foregroundColor(Theme.textSecondary)
                                    TextField("http://server.com:8080", text: $serverURL)
                                        .keyboardType(.URL)
                                        .autocapitalization(.none)
                                        .disableAutocorrection(true)
                                        .foregroundColor(.white)
                                        .padding()
                                        .background(Color.white.opacity(0.08))
                                        .cornerRadius(10)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Username")
                                        .font(.caption)
                                        .foregroundColor(Theme.textSecondary)
                                    TextField("Username", text: $username)
                                        .autocapitalization(.none)
                                        .disableAutocorrection(true)
                                        .foregroundColor(.white)
                                        .padding()
                                        .background(Color.white.opacity(0.08))
                                        .cornerRadius(10)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Password")
                                        .font(.caption)
                                        .foregroundColor(Theme.textSecondary)
                                    SecureField("Password", text: $password)
                                        .foregroundColor(.white)
                                        .padding()
                                        .background(Color.white.opacity(0.08))
                                        .cornerRadius(10)
                                }
                            }
                        }
                        
                        if let error = manager.errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.top, 4)
                        }
                        
                        Button(action: {
                            login()
                        }) {
                            HStack {
                                Spacer()
                                if manager.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("Login")
                                        .fontWeight(.bold)
                                }
                                Spacer()
                            }
                            .padding()
                            .background(
                                Group {
                                    if !canLogin {
                                        Color.gray
                                    } else {
                                        Theme.brandGradient
                                    }
                                }
                            )
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(!canLogin || manager.isLoading)
                        .padding(.top, 10)
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    Spacer()
                }
            }
        }
    }
    
    private var canLogin: Bool {
        if loginMethod == 0 {
            return !playlistURL.isEmpty
        } else {
            return !serverURL.isEmpty && !username.isEmpty && !password.isEmpty
        }
    }
    
    private func login() {
        if loginMethod == 0 {
            manager.loadPlaylist(from: playlistURL)
        } else {
            // Construct M3U link under the hood
            let cleanURL = serverURL.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            let url = "\(cleanURL)/get.php?username=\(username)&password=\(password)&type=m3u_plus&output=ts"
            manager.loadPlaylist(from: url)
        }
    }
}
