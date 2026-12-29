import Foundation

nonisolated enum ThemeAppearance: String, Codable, CaseIterable, Sendable {
    case system
    case dark
    case light
}

nonisolated struct SpaceTheme: Hashable, Codable, Sendable {
    var base: String
    var gradient: Bool
    var intensity: Double
    var tint: Double
    var vibrance: Double
    var contrast: Bool
    var grain: Double
    var appearance: ThemeAppearance

    static let standard = SpaceTheme(
        base: "#9B8CFF",
        gradient: false,
        intensity: 0.5,
        tint: 0.5,
        appearance: .dark
    )

    init(
        base: String,
        gradient: Bool,
        intensity: Double,
        tint: Double,
        vibrance: Double = 0.5,
        contrast: Bool = false,
        grain: Double = 0,
        appearance: ThemeAppearance
    ) {
        self.base = base
        self.gradient = gradient
        self.intensity = intensity
        self.tint = tint
        self.vibrance = vibrance
        self.contrast = contrast
        self.grain = grain
        self.appearance = appearance
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let standard = SpaceTheme.standard
        base = try container.decodeIfPresent(String.self, forKey: .base) ?? standard.base
        gradient = try container.decodeIfPresent(Bool.self, forKey: .gradient) ?? standard.gradient
        intensity = try container.decodeIfPresent(Double.self, forKey: .intensity) ?? standard
            .intensity
        tint = try container.decodeIfPresent(Double.self, forKey: .tint) ?? standard.tint
        vibrance = try container.decodeIfPresent(Double.self, forKey: .vibrance) ?? standard
            .vibrance
        contrast = try container.decodeIfPresent(Bool.self, forKey: .contrast) ?? standard.contrast
        grain = try container.decodeIfPresent(Double.self, forKey: .grain) ?? standard.grain
        appearance = try container.decodeIfPresent(ThemeAppearance.self, forKey: .appearance)
            ?? standard.appearance
    }

    static let incognito = SpaceTheme(
        base: "#000000",
        gradient: false,
        intensity: 0,
        tint: 0,
        appearance: .dark
    )

    static func background(of theme: SpaceTheme?, dark: Bool) -> RGB {
        if theme == incognito { return RGB(red: 0, green: 0, blue: 0) }
        let theme = theme ?? standard
        let base = theme.rgb ?? RGB(red: 0.608, green: 0.549, blue: 1)
        let floor = dark ? 0.08 : 0.96
        let mix = min(max(theme.tint, 0), 1) * theme.tintStrength
        return RGB(
            red: floor + (base.red - floor) * mix,
            green: floor + (base.green - floor) * mix,
            blue: floor + (base.blue - floor) * mix
        ).quantised
    }

    static func backgroundEnd(of theme: SpaceTheme?, dark: Bool) -> RGB {
        let theme = theme ?? standard
        let top = background(of: theme, dark: dark)
        guard theme.gradient, let base = theme.rgb else { return top }
        var deep = base.hsl
        deep.lightness = dark ? 0.22 + theme.glow * 0.3 : 0.86 - theme.glow * 0.2
        deep.saturation = max(deep.saturation, theme.glow)
        let deepRGB = RGB(deep)
        let amount = min(max(theme.intensity, 0), 1) * (0.8 + theme.glow * 0.2)
        return RGB(
            red: top.red + (deepRGB.red - top.red) * amount,
            green: top.green + (deepRGB.green - top.green) * amount,
            blue: top.blue + (deepRGB.blue - top.blue) * amount
        ).quantised
    }

    var glow: Double { max(0, min(vibrance, 1) - 0.5) * 2 }

    var tintStrength: Double {
        vibrance <= 0.5 ? 0.7 * max(vibrance, 0) : 0.35 + glow * 0.5
    }

    var rgb: RGB? {
        var hex = base.trimmingCharacters(in: .whitespaces)
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard hex.count == 6, let value = UInt32(hex, radix: 16) else { return nil }
        return RGB(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}

nonisolated struct RGB: Hashable, Sendable {
    var red: Double
    var green: Double
    var blue: Double

    init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    init(_ hsl: HSL) {
        let chroma = (1 - abs(2 * hsl.lightness - 1)) * hsl.saturation
        let sector = (hsl.hue / 60).truncatingRemainder(dividingBy: 6)
        let second = chroma * (1 - abs(sector.truncatingRemainder(dividingBy: 2) - 1))
        let parts: [Double] = switch Int(sector) {
        case 0: [chroma, second, 0]
        case 1: [second, chroma, 0]
        case 2: [0, chroma, second]
        case 3: [0, second, chroma]
        case 4: [second, 0, chroma]
        default: [chroma, 0, second]
        }
        let lift = hsl.lightness - chroma / 2
        self.init(red: parts[0] + lift, green: parts[1] + lift, blue: parts[2] + lift)
    }

    var hsl: HSL {
        let high = max(red, green, blue)
        let low = min(red, green, blue)
        let delta = high - low
        let lightness = (high + low) / 2
        guard delta > 0 else { return HSL(hue: 0, saturation: 0, lightness: lightness) }
        let saturation = delta / (1 - abs(2 * lightness - 1))
        let hue: Double = switch high {
        case red: ((green - blue) / delta).truncatingRemainder(dividingBy: 6)
        case green: (blue - red) / delta + 2
        default: (red - green) / delta + 4
        }
        return HSL(
            hue: (hue * 60 + 360).truncatingRemainder(dividingBy: 360),
            saturation: saturation,
            lightness: lightness
        )
    }

    var quantised: RGB {
        RGB(red: Self.channel(red), green: Self.channel(green), blue: Self.channel(blue))
    }

    var hex: String {
        String(format: "#%02X%02X%02X", Self.byte(red), Self.byte(green), Self.byte(blue))
    }

    private static func byte(_ value: Double) -> Int {
        Int((min(max(value, 0), 1) * 255).rounded())
    }

    private static func channel(_ value: Double) -> Double {
        Double(byte(value)) / 255
    }
}

nonisolated struct HSL: Hashable, Sendable {
    var hue: Double
    var saturation: Double
    var lightness: Double
}
