import Foundation
import Combine
import SwiftUI

class IPTVManager: ObservableObject {
    static let shared = IPTVManager()
    
    @Published var categories: [IPTVCategory] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var isAuthenticated: Bool = false
    
    private init() {}
    
    /// Loads an M3U playlist from a URL
    func loadPlaylist(from urlString: String) {
        guard let url = URL(string: urlString) else {
            self.errorMessage = "Invalid Playlist URL"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = "Failed to load playlist: \(error.localizedDescription)"
                    self.isLoading = false
                    return
                }
                
                guard let data = data, let content = String(data: data, encoding: .utf8) else {
                    self.errorMessage = "Invalid playlist format"
                    self.isLoading = false
                    return
                }
                
                self.parseM3U(content: content)
            }
        }.resume()
    }
    
    /// Basic M3U Parser
    private func parseM3U(content: String) {
        let lines = content.components(separatedBy: .newlines)
        var parsedChannels: [IPTVChannel] = []
        
        var currentName = ""
        var currentLogo: URL? = nil
        var currentGroup = "Uncategorized"
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { continue }
            
            if trimmed.hasPrefix("#EXTINF:") {
                // Parse attributes
                // Extract tvg-logo
                if let logoRange = trimmed.range(of: "tvg-logo=\"") {
                    let substring = trimmed[logoRange.upperBound...]
                    if let endRange = substring.range(of: "\"") {
                        let logoString = String(substring[..<endRange.lowerBound])
                        currentLogo = URL(string: logoString)
                    }
                } else {
                    currentLogo = nil
                }
                
                // Extract group-title
                if let groupRange = trimmed.range(of: "group-title=\"") {
                    let substring = trimmed[groupRange.upperBound...]
                    if let endRange = substring.range(of: "\"") {
                        currentGroup = String(substring[..<endRange.lowerBound])
                    }
                } else {
                    currentGroup = "Uncategorized"
                }
                
                // Extract channel name (after the last comma)
                if let lastComma = trimmed.lastIndex(of: ",") {
                    let nameStart = trimmed.index(after: lastComma)
                    currentName = String(trimmed[nameStart...]).trimmingCharacters(in: .whitespaces)
                } else {
                    currentName = "Unknown Channel"
                }
                
            } else if !trimmed.hasPrefix("#") {
                // This line should be the stream URL (could end with .m3u8, .ts, .mp4, or even .png)
                if let url = URL(string: trimmed) {
                    let channel = IPTVChannel(
                        id: UUID().uuidString,
                        name: currentName.isEmpty ? "Unknown" : currentName,
                        streamURL: url,
                        logoURL: currentLogo,
                        groupName: currentGroup,
                        streamType: .live
                    )
                    parsedChannels.append(channel)
                }
                
                // Reset for next
                currentName = ""
                currentLogo = nil
                currentGroup = "Uncategorized"
            }
        }
        
        // Group channels into categories
        let grouped = Dictionary(grouping: parsedChannels, by: { $0.groupName })
        var parsedCategories: [IPTVCategory] = []
        
        for (groupName, channels) in grouped {
            let category = IPTVCategory(id: groupName, name: groupName, channels: channels)
            parsedCategories.append(category)
        }
        
        // Sort categories alphabetically
        self.categories = parsedCategories.sorted { $0.name < $1.name }
        
        self.isLoading = false
        if !self.categories.isEmpty {
            self.isAuthenticated = true
        } else {
            self.errorMessage = "No channels found in this playlist."
        }
    }
    
    func logout() {
        self.categories.removeAll()
        self.isAuthenticated = false
        self.errorMessage = nil
    }
}
