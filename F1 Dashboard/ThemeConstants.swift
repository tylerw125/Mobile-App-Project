import SwiftUI

// MARK: - F1 Color Palette
struct F1Colors {
    static let f1Red         = Color(hex: "#E10600")
    static let background    = Color(hex: "#15151E")
    static let surface       = Color(hex: "#1E1E2E")
    static let surfaceAlt    = Color(hex: "#2A2A3E")
    static let primaryText   = Color.white
    static let secondaryText = Color(hex: "#8A8A9A")
    static let divider       = Color(hex: "#2E2E3E")

    // MARK: Team Colors
    static let redBull      = Color(hex: "#0600EF")
    static let ferrari      = Color(hex: "#DC0000")
    static let mercedes     = Color(hex: "#00D2BE")
    static let mclaren      = Color(hex: "#FF8000")
    static let astonMartin  = Color(hex: "#006F62")
    static let alpine       = Color(hex: "#0090FF")
    static let williams     = Color(hex: "#005AFF")
    static let vcarb        = Color(hex: "#1B3F8B")
    static let kickSauber   = Color(hex: "#52E252")
    static let haas         = Color(hex: "#B6BABD")

    static func teamColor(for constructorId: String) -> Color {
        switch constructorId.lowercased() {
        case "red_bull", "redbull":       return redBull
        case "ferrari":                    return ferrari
        case "mercedes":                   return mercedes
        case "mclaren":                    return mclaren
        case "aston_martin", "astonmartin": return astonMartin
        case "alpine":                     return alpine
        case "williams":                   return williams
        case "rb", "alphatauri", "vcarb":  return vcarb
        case "sauber", "kick_sauber", "alfa": return kickSauber
        case "haas":                       return haas
        default:                           return Color.gray
        }
    }
}

// MARK: - Hex Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255
        )
    }
}

// MARK: - Typography
struct F1Typography {
    static let largeTitle  = Font.system(size: 34, weight: .black, design: .default)
    static let title       = Font.system(size: 24, weight: .bold,  design: .default)
    static let title2      = Font.system(size: 20, weight: .bold,  design: .default)
    static let headline    = Font.system(size: 17, weight: .semibold, design: .default)
    static let body        = Font.system(size: 15, weight: .regular, design: .default)
    static let caption     = Font.system(size: 12, weight: .medium, design: .default)
    static let tabNum      = Font.system(size: 28, weight: .black, design: .default)
}

// MARK: - Nationality Flag Helper
struct F1Flags {
    static func flag(for nationality: String) -> String {
        switch nationality.lowercased() {
        case "dutch", "netherlands":    return "🇳🇱"
        case "british", "uk":           return "🇬🇧"
        case "monegasque", "monaco":    return "🇲🇨"
        case "spanish", "spain":        return "🇪🇸"
        case "mexican", "mexico":       return "🇲🇽"
        case "australian", "australia": return "🇦🇺"
        case "canadian", "canada":      return "🇨🇦"
        case "german", "germany":       return "🇩🇪"
        case "french", "france":        return "🇫🇷"
        case "finnish", "finland":      return "🇫🇮"
        case "japanese", "japan":       return "🇯🇵"
        case "chinese", "china":        return "🇨🇳"
        case "thai", "thailand":        return "🇹🇭"
        case "american", "usa":         return "🇺🇸"
        case "danish", "denmark":       return "🇩🇰"
        case "italian", "italy":        return "🇮🇹"
        case "austrian", "austria":     return "🇦🇹"
        case "argentinian", "argentina":return "🇦🇷"
        case "brazilian", "brazil":     return "🇧🇷"
        case "new zealander":           return "🇳🇿"
        default:                        return "🏁"
        }
    }
}
