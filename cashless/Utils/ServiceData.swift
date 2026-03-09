import Foundation

struct ServiceInfo: Identifiable {
    let id = UUID()
    let name: String
    let categoryId: String
    let iconName: String
}

enum ServiceData {
    static let presetServices: [ServiceInfo] = [
        // 動画配信
        ServiceInfo(name: "Netflix", categoryId: "subscription", iconName: "play.tv"),
        ServiceInfo(name: "Amazon Prime Video", categoryId: "subscription", iconName: "play.tv"),
        ServiceInfo(name: "Disney+", categoryId: "subscription", iconName: "play.tv"),
        ServiceInfo(name: "U-NEXT", categoryId: "subscription", iconName: "play.tv"),
        ServiceInfo(name: "Hulu", categoryId: "subscription", iconName: "play.tv"),
        ServiceInfo(name: "YouTube Premium", categoryId: "subscription", iconName: "play.tv"),
        ServiceInfo(name: "Apple TV+", categoryId: "subscription", iconName: "appletv"),

        // 音楽配信
        ServiceInfo(name: "Spotify", categoryId: "subscription", iconName: "music.note"),
        ServiceInfo(name: "Apple Music", categoryId: "subscription", iconName: "music.note"),
        ServiceInfo(name: "Amazon Music", categoryId: "subscription", iconName: "music.note"),
        ServiceInfo(name: "LINE MUSIC", categoryId: "subscription", iconName: "music.note"),
        ServiceInfo(name: "YouTube Music", categoryId: "subscription", iconName: "music.note"),

        // クラウドストレージ
        ServiceInfo(name: "iCloud", categoryId: "subscription", iconName: "icloud"),
        ServiceInfo(name: "Google One", categoryId: "subscription", iconName: "cloud"),
        ServiceInfo(name: "Dropbox", categoryId: "subscription", iconName: "cloud"),
        ServiceInfo(name: "OneDrive", categoryId: "subscription", iconName: "cloud"),

        // ゲーム
        ServiceInfo(name: "PlayStation Plus", categoryId: "subscription", iconName: "gamecontroller"),
        ServiceInfo(name: "Nintendo Switch Online", categoryId: "subscription", iconName: "gamecontroller"),
        ServiceInfo(name: "Xbox Game Pass", categoryId: "subscription", iconName: "gamecontroller"),
        ServiceInfo(name: "Apple Arcade", categoryId: "subscription", iconName: "gamecontroller"),

        // 通信
        ServiceInfo(name: "docomo", categoryId: "communication", iconName: "antenna.radiowaves.left.and.right"),
        ServiceInfo(name: "au", categoryId: "communication", iconName: "antenna.radiowaves.left.and.right"),
        ServiceInfo(name: "SoftBank", categoryId: "communication", iconName: "antenna.radiowaves.left.and.right"),
        ServiceInfo(name: "楽天モバイル", categoryId: "communication", iconName: "antenna.radiowaves.left.and.right"),
        ServiceInfo(name: "UQ mobile", categoryId: "communication", iconName: "antenna.radiowaves.left.and.right"),
        ServiceInfo(name: "Y!mobile", categoryId: "communication", iconName: "antenna.radiowaves.left.and.right"),

        // 光熱費
        ServiceInfo(name: "東京電力", categoryId: "utilities", iconName: "bolt"),
        ServiceInfo(name: "関西電力", categoryId: "utilities", iconName: "bolt"),
        ServiceInfo(name: "東京ガス", categoryId: "utilities", iconName: "flame"),
        ServiceInfo(name: "大阪ガス", categoryId: "utilities", iconName: "flame"),
        ServiceInfo(name: "水道", categoryId: "utilities", iconName: "drop"),

        // ショッピング
        ServiceInfo(name: "Amazon Prime", categoryId: "subscription", iconName: "cart"),
        ServiceInfo(name: "楽天", categoryId: "subscription", iconName: "cart"),
        ServiceInfo(name: "Costco", categoryId: "subscription", iconName: "cart"),

        // ニュース・学習
        ServiceInfo(name: "日経電子版", categoryId: "subscription", iconName: "newspaper"),
        ServiceInfo(name: "NewsPicks", categoryId: "subscription", iconName: "newspaper"),
        ServiceInfo(name: "Audible", categoryId: "subscription", iconName: "headphones"),
        ServiceInfo(name: "Kindle Unlimited", categoryId: "subscription", iconName: "book"),

        // その他
        ServiceInfo(name: "Adobe Creative Cloud", categoryId: "subscription", iconName: "paintbrush"),
        ServiceInfo(name: "Microsoft 365", categoryId: "subscription", iconName: "doc.text"),
        ServiceInfo(name: "Notion", categoryId: "subscription", iconName: "note.text"),
        ServiceInfo(name: "1Password", categoryId: "subscription", iconName: "lock"),
    ]

    static func search(_ query: String) -> [ServiceInfo] {
        guard !query.isEmpty else { return presetServices }
        let lowercased = query.lowercased()
        return presetServices.filter { $0.name.lowercased().contains(lowercased) }
    }
}
