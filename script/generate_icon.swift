#!/usr/bin/swift

import AppKit
import Foundation

guard CommandLine.arguments.count == 2 else {
    fputs("usage: generate_icon.swift <output.iconset>\n", stderr)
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

    NSGraphicsContext.restoreGraphicsState()

    guard let data = bitmap.representation(using: .png, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    return data
}

for variant in variants {
    let data = try renderIcon(pixels: variant.pixels)
    try data.write(to: outputDirectory.appendingPathComponent(variant.name))
}
