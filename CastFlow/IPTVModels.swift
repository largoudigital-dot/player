import Foundation

// MARK: - IPTV Models
struct IPTVChannel: Identifiable, Hashable {
    let id: String
    let name: String
    let streamURL: URL
    let logoURL: URL?
    let groupName: String
    let streamType: StreamType
    
    enum StreamType: String {
        case live = "Live"
        case vod = "VOD"
        case series = "Series"
    }
}

struct IPTVCategory: Identifiable, Hashable {
    let id: String
    let name: String
    var channels: [IPTVChannel]
}

// Model for user's credentials
struct IPTVCredentials {
    let url: String
    let isM3U: Bool
    // For Xtream
    let username: String?
    let password: String?
}
