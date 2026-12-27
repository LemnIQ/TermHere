#!/usr/bin/swift

import AppKit
import Foundation

let aliasIcon = CommandLine.arguments.dropFirst(2).first == "--alias"
guard CommandLine.arguments.count == (aliasIcon ? 3 : 2) else {
    fputs("usage: generate_icon.swift <output.iconset> [--alias]\n", stderr)
    exit(2)
}

let outputDirectory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let fileManager = FileManager.default

try? fileManager.removeItem(at: outputDirectory)
try fileManager.createDirectory(at: outputDirectory, withIntermediateDirectories: true)

let variants: [(name: String, pixels: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

// Finder pins the app itself. The circular glass effect is part of the
// small icon artwork, so the shortcut keeps its normal one-click action.
func drawToolbarIcon(pixels: Int) {
    let scale = CGFloat(pixels) / 64
    let circle = NSBezierPath(ovalIn: NSRect(
        x: scale, y: scale, width: 62 * scale, height: 62 * scale
    ))
    func graphite(_ white: CGFloat) -> NSColor {
        NSColor(srgbRed: white + 0.018, green: white + 0.006, blue: white - 0.009, alpha: 0.97)
    }
    NSGradient(colors: [graphite(0.31), graphite(0.245), graphite(0.255), graphite(0.30)])!
        .draw(in: circle, angle: -90)
    circle.lineWidth = 1.2 * scale
    NSColor(white: 0.02, alpha: 0.62).setStroke()
    circle.stroke()

    // A narrow specular rim fades out at the sides of the button.
    let rim = NSBezierPath(ovalIn: NSRect(
        x: 1.65 * scale, y: 1.65 * scale, width: 60.7 * scale, height: 60.7 * scale
    ))
    let inside = NSBezierPath(ovalIn: rim.bounds.insetBy(dx: scale, dy: scale))
    rim.append(inside)
    rim.windingRule = .evenOdd
    NSGradient(colors: [
        NSColor(white: 1, alpha: 0.29), NSColor(white: 1, alpha: 0.06),
        NSColor.clear, NSColor(white: 1, alpha: 0.04), NSColor(white: 1, alpha: 0.23)
    ])!.draw(in: rim, angle: -90)

    let path = NSBezierPath()
    func point(_ x: CGFloat, _ y: CGFloat) -> NSPoint {
        NSPoint(x: x * scale, y: y * scale)
    }
    path.move(to: point(16, 23))
    path.line(to: point(16, 41))
    path.curve(to: point(20, 45), controlPoint1: point(16, 44), controlPoint2: point(17, 45))
    path.line(to: point(26, 45))
    path.curve(to: point(31, 41), controlPoint1: point(29, 45), controlPoint2: point(29, 41))
    path.line(to: point(44, 41))
    path.curve(to: point(48, 37), controlPoint1: point(47, 41), controlPoint2: point(48, 40))
    path.line(to: point(48, 23))
    path.curve(to: point(44, 19), controlPoint1: point(48, 20), controlPoint2: point(47, 19))
    path.line(to: point(20, 19))
    path.curve(to: point(16, 23), controlPoint1: point(17, 19), controlPoint2: point(16, 20))
    path.close()
    if pixels > 16 {
        path.move(to: point(16, 39.5))
        path.line(to: point(46, 39.5))
    }
    path.lineJoinStyle = .round
    path.lineCapStyle = .round
    path.lineWidth = (pixels == 16 ? 4 : 2.8) * scale
    NSColor(srgbRed: 0.99, green: 0.98, blue: 0.96, alpha: 1).setStroke()
    path.stroke()
    path.removeAllPoints()
    path.move(to: point(24, 34))
    path.line(to: point(29, 30))
    path.line(to: point(24, 26))
    path.move(to: point(33, 25.5))
    path.line(to: point(40, 25.5))
    path.lineWidth = (pixels == 16 ? 3.6 : 2.4) * scale
    path.stroke()
}

func renderIcon(pixels: Int) throws -> Data {
    let size = NSSize(width: pixels, height: pixels)
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixels,
        pixelsHigh: pixels,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        throw CocoaError(.fileWriteUnknown)
    }

    bitmap.size = size
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)

    if aliasIcon || pixels <= 64 {
        drawToolbarIcon(pixels: pixels)
    } else {
        drawFullColorIcon(pixels: pixels)
    }
    NSGraphicsContext.restoreGraphicsState()

    guard let data = bitmap.representation(using: .png, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    return data
}

func drawFullColorIcon(pixels: Int) {
    let scale = CGFloat(pixels) / 1024
    NSGraphicsContext.current?.imageInterpolation = .high

    let iconRect = NSRect(x: 42 * scale, y: 42 * scale, width: 940 * scale, height: 940 * scale)
    let iconPath = NSBezierPath(
        roundedRect: iconRect,
        xRadius: 230 * scale,
        yRadius: 230 * scale
    )
    let background = NSGradient(colors: [
        NSColor(red: 0.15, green: 0.07, blue: 0.32, alpha: 1),
        NSColor(red: 0.10, green: 0.28, blue: 0.43, alpha: 1)
    ])!
    background.draw(in: iconPath, angle: -48)

    let glowRect = NSRect(x: 110 * scale, y: 410 * scale, width: 730 * scale, height: 620 * scale)
    let glow = NSGradient(colors: [
        NSColor(red: 0.33, green: 0.95, blue: 0.77, alpha: 0.32),
        NSColor.clear
    ])!
    glow.draw(in: NSBezierPath(ovalIn: glowRect), relativeCenterPosition: .zero)

    let folder = NSBezierPath()
    folder.move(to: NSPoint(x: 206 * scale, y: 318 * scale))
    folder.line(to: NSPoint(x: 206 * scale, y: 664 * scale))
    folder.curve(
        to: NSPoint(x: 248 * scale, y: 706 * scale),
        controlPoint1: NSPoint(x: 206 * scale, y: 688 * scale),
        controlPoint2: NSPoint(x: 224 * scale, y: 706 * scale)
    )
    folder.line(to: NSPoint(x: 428 * scale, y: 706 * scale))
    folder.line(to: NSPoint(x: 505 * scale, y: 784 * scale))
    folder.line(to: NSPoint(x: 776 * scale, y: 784 * scale))
    folder.curve(
        to: NSPoint(x: 818 * scale, y: 742 * scale),
        controlPoint1: NSPoint(x: 800 * scale, y: 784 * scale),
        controlPoint2: NSPoint(x: 818 * scale, y: 766 * scale)
    )
    folder.line(to: NSPoint(x: 818 * scale, y: 318 * scale))
    folder.close()

    NSColor(red: 0.90, green: 1.00, blue: 0.97, alpha: 0.98).setFill()
    folder.fill()

    let inset = NSBezierPath(
        roundedRect: NSRect(x: 274 * scale, y: 382 * scale, width: 476 * scale, height: 260 * scale),
        xRadius: 54 * scale,
        yRadius: 54 * scale
    )
    NSColor(red: 0.16, green: 0.09, blue: 0.32, alpha: 1).setFill()
    inset.fill()

    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .center
    let prompt = "› _" as NSString
    let attributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.monospacedSystemFont(ofSize: 178 * scale, weight: .black),
        .foregroundColor: NSColor.white,
        .paragraphStyle: paragraph
    ]
    prompt.draw(
        in: NSRect(x: 290 * scale, y: 403 * scale, width: 446 * scale, height: 206 * scale),
        withAttributes: attributes
    )

}

for variant in variants {
    let data = try renderIcon(pixels: variant.pixels)
    try data.write(to: outputDirectory.appendingPathComponent(variant.name))
}
