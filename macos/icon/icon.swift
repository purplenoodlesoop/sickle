import AppKit
import CoreGraphics

let output = URL(fileURLWithPath: CommandLine.arguments[1])
let android = CommandLine.arguments.count > 2 && CommandLine.arguments[2] == "android"
let sizes: [(Int, Int)] = [
    (16, 1),
    (16, 2),
    (32, 1),
    (32, 2),
    (128, 1),
    (128, 2),
    (256, 1),
    (256, 2),
    (512, 1),
    (512, 2),
]
try? FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

func draw(_ pixels: Int) -> CGImage {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let context = CGContext(
        data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    let s = CGFloat(pixels)
    let margin = s * 0.1
    let plate = CGRect(x: margin, y: margin, width: s - 2 * margin, height: s - 2 * margin)
    let plateColor = CGColor(red: 0.07, green: 0.05, blue: 0.12, alpha: 1)
    context.setShadow(
        offset: CGSize(width: 0, height: -s * 0.008),
        blur: s * 0.03,
        color: CGColor(gray: 0, alpha: 0.55)
    )
    context.setFillColor(plateColor)
    context.addPath(CGPath(
        roundedRect: plate,
        cornerWidth: plate.width * 0.225,
        cornerHeight: plate.width * 0.225,
        transform: nil
    ))
    context.fillPath()
    context.setShadow(offset: .zero, blur: 0, color: nil)
    context.saveGState()
    context.addPath(CGPath(
        roundedRect: plate,
        cornerWidth: plate.width * 0.225,
        cornerHeight: plate.width * 0.225,
        transform: nil
    ))
    context.clip()
    arcs(in: context, plate: plate, size: s)
    context.restoreGState()
    return context.makeImage()!
}

func arcs(in context: CGContext, plate: CGRect, size s: CGFloat) {
    let center = CGPoint(x: plate.midX, y: plate.minY + plate.height * 0.3)
    let tones: [(CGFloat, CGFloat, CGFloat)] = [
        (0.82, 0.73, 1.0), (0.67, 0.55, 0.98), (0.55, 0.36, 0.96), (0.43, 0.16, 0.85),
    ]
    let outer = plate.width * 0.44
    let band = plate.width * 0.062
    let gap = plate.width * 0.012
    for (index, tone) in tones.enumerated() {
        let radius = outer - CGFloat(index) * (band + gap) - band / 2
        let color = CGColor(red: tone.0, green: tone.1, blue: tone.2, alpha: 1)
        for (blur, alpha) in [(s * 0.09, 0.45), (s * 0.035, 0.7), (0.0, 1.0)] {
            context.setShadow(
                offset: .zero,
                blur: blur,
                color: CGColor(red: tone.0, green: tone.1, blue: tone.2, alpha: alpha)
            )
            context.setStrokeColor(color)
            context.setLineWidth(band)
            context.setLineCap(.round)
            context.addArc(
                center: center,
                radius: radius,
                startAngle: .pi * 0.08,
                endAngle: .pi * 0.92,
                clockwise: false
            )
            context.strokePath()
        }
    }
}

func foreground(_ pixels: Int) -> CGImage {
    let s = CGFloat(pixels)
    let side = s * 66 / 108
    let plate = CGRect(x: (s - side) / 2, y: (s - side) / 2, width: side, height: side)
    let probe = canvas(pixels)
    arcs(in: probe, plate: plate, size: s * 0.7)
    let bounds = inked(probe, pixels)
    let context = canvas(pixels)
    context.translateBy(x: s / 2 - bounds.midX, y: s / 2 - bounds.midY)
    arcs(in: context, plate: plate, size: s * 0.7)
    return context.makeImage()!
}

func canvas(_ pixels: Int) -> CGContext {
    CGContext(
        data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: pixels * 4,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
}

func inked(_ context: CGContext, _ pixels: Int) -> CGRect {
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
    var (left, right, low, high) = (pixels, 0, pixels, 0)
    for row in 0 ..< pixels {
        for column in 0 ..< pixels where bytes[(row * pixels + column) * 4 + 3] > 128 {
            left = min(left, column)
            right = max(right, column)
            low = min(low, row)
            high = max(high, row)
        }
    }
    let y = CGFloat(pixels - 1 - high)
    return CGRect(x: CGFloat(left), y: y, width: CGFloat(right - left), height: CGFloat(high - low))
}

if android {
    for (folder, pixels) in [
        ("mdpi", 108),
        ("hdpi", 162),
        ("xhdpi", 216),
        ("xxhdpi", 324),
        ("xxxhdpi", 432),
    ] {
        let directory = output.appendingPathComponent("mipmap-\(folder)")
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let rep = NSBitmapImageRep(cgImage: foreground(pixels))
        try! rep.representation(using: .png, properties: [:])!
            .write(to: directory.appendingPathComponent("ic_launcher_foreground.png"))
    }
    exit(0)
}

for (points, scale) in sizes {
    let image = draw(points * scale)
    let rep = NSBitmapImageRep(cgImage: image)
    let data = rep.representation(using: .png, properties: [:])!
    let name = scale == 1 ? "icon_\(points)x\(points).png" : "icon_\(points)x\(points)@2x.png"
    try! data.write(to: output.appendingPathComponent(name))
}
