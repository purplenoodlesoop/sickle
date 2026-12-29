import AppKit

@MainActor
enum GrainLayer {
    static let tile = 256

    static func make() -> CALayer {
        let layer = CALayer()
        layer.backgroundColor = NSColor(patternImage: noise()).cgColor
        layer.compositingFilter = "softLightBlendMode"
        layer.opacity = 0
        return layer
    }

    static func opacity(for theme: SpaceTheme?, dark: Bool) -> Float {
        let grain = min(max(theme?.grain ?? 0, 0), 1)
        return Float(grain * (dark ? 0.5 : 0.35))
    }

    private static func noise() -> NSImage {
        var seed: UInt64 = 0x9E37_79B9_7F4A_7C15
        let bytes = [UInt8](unsafeUninitializedCapacity: tile * tile) { buffer, count in
            for index in 0 ..< tile * tile {
                seed ^= seed << 13
                seed ^= seed >> 7
                seed ^= seed << 17
                buffer[index] = UInt8(truncatingIfNeeded: seed >> 56)
            }
            count = tile * tile
        }
        let data = Data(bytes)
        guard let provider = CGDataProvider(data: data as CFData),
              let image = CGImage(
                  width: tile,
                  height: tile,
                  bitsPerComponent: 8,
                  bitsPerPixel: 8,
                  bytesPerRow: tile,
                  space: CGColorSpaceCreateDeviceGray(),
                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
                  provider: provider,
                  decode: nil,
                  shouldInterpolate: false,
                  intent: .defaultIntent
              )
        else { return NSImage(size: NSSize(width: tile, height: tile)) }
        return NSImage(cgImage: image, size: NSSize(width: tile / 2, height: tile / 2))
    }
}
