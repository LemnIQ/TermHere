import AppKit

// Finder supplies the icons and filenames. Coordinates below are points
// measured from the top left of the 640 x 440 Finder content area.
let width = 640
let height = 440
let mint = NSColor(srgbRed: 0.47, green: 1, blue: 0.8, alpha: 1)
let output = URL(fileURLWithPath: CommandLine.arguments[1])

func draw(_ scale: Int) throws {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width * scale,
        pixelsHigh: height * scale, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0)!
    let graphics = NSGraphicsContext(bitmapImageRep: bitmap)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = graphics
    let ctx = graphics.cgContext
    let factor = CGFloat(scale)
    ctx.scaleBy(x: factor, y: factor)
    let canvas = CGRect(x: 0, y: 0, width: width, height: height)
    NSColor(srgbRed: 0.065, green: 0.04, blue: 0.09, alpha: 1).setFill()
    canvas.fill()

    func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
        CGRect(x: x, y: CGFloat(height) - y - h, width: w, height: h).fill()
    }

    for row in 0..<38 {
        for column in 0..<69 {
            let x = CGFloat(14 + column * 9)
            let y = CGFloat(18 + row * 9)
            let radius = hypot((x - 320) / 345, (y - 158) / 198)
            let fade = max(0, 1 - radius * radius)
            mint.withAlphaComponent(0.065 + 0.64 * fade * fade).setFill()
            rect(x, y, 0.75, 0.75)
        }
    }
    mint.setFill()
    for x: CGFloat in [16, 624] {
        for y: CGFloat in [18, 270] {
            rect(x - 3.25, y - 0.6, 6.5, 1.2)
            rect(x - 0.6, y - 3.25, 1.2, 6.5)
        }
    }

    func label(_ text: String, size: CGFloat, x: CGFloat? = nil, centerY: CGFloat) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: size, weight: .semibold),
            .foregroundColor: mint
        ]
        let bounds = (text as NSString).size(withAttributes: attributes)
        let left = x ?? ((CGFloat(width) - bounds.width) / 2).rounded()
        (text as NSString).draw(at: CGPoint(x: left, y: (CGFloat(height) - centerY - bounds.height / 2).rounded()),
                                withAttributes: attributes)
        return left + bounds.width
    }
    let end = label("> install TermHere", size: 16, x: 30, centerY: 30)
    rect(end.rounded() + 2, 22, 9, 16)
    for i in 0..<12 {
        rect(235 + CGFloat(i) * 9, 156.25, 3.5, 3.5)
    }
    mint.setStroke()
    for x: CGFloat in [358, 373, 388] {
        let arrow = NSBezierPath()
        arrow.move(to: CGPoint(x: x, y: 290))
        arrow.line(to: CGPoint(x: x + 8, y: 282))
        arrow.line(to: CGPoint(x: x, y: 274))
        arrow.lineWidth = 3.8
        arrow.stroke()
    }
    // Finder draws filenames in black over custom backgrounds. Use mint
    // reverse-video fields aligned with the live Finder caption baselines.
    mint.withAlphaComponent(0.93).setFill()
    for x: CGFloat in [160, 480] {
        NSBezierPath(roundedRect: CGRect(x: x - 62, y: 184, width: 124, height: 28),
                     xRadius: 3, yRadius: 3).fill()
    }
    mint.withAlphaComponent(0.7).setFill()
    rect(0, 281, CGFloat(width), 1 / factor)
    _ = label("Drag TermHere to Applications", size: 14, centerY: 299)
    NSGraphicsContext.restoreGraphicsState()
    bitmap.size = canvas.size
    let filename = scale == 1 ? "terminal.png" : "terminal@2x.png"
    try bitmap.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent(filename))
}

try draw(1)
try draw(2)
