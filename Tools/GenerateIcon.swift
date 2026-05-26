import AppKit

let outputPath = CommandLine.arguments.dropFirst().first ?? "FYM/FYM/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
let size = 1024
let image = NSImage(size: NSSize(width: size, height: size))

image.lockFocus()

let rect = NSRect(x: 0, y: 0, width: size, height: size)
NSColor(red: 0.025, green: 0.035, blue: 0.035, alpha: 1).setFill()
rect.fill()

let glow = NSBezierPath(ovalIn: NSRect(x: 318, y: 318, width: 388, height: 388))
NSColor(red: 0.30, green: 1.0, blue: 0.38, alpha: 0.16).setFill()
glow.fill()

let ringRect = NSRect(x: 332, y: 332, width: 360, height: 360)
let ring = NSBezierPath(ovalIn: ringRect)
ring.lineWidth = 34
NSColor(red: 0.35, green: 1.0, blue: 0.42, alpha: 1).setStroke()
ring.stroke()

let dot = NSBezierPath(ovalIn: NSRect(x: 466, y: 466, width: 92, height: 92))
NSColor(red: 1.0, green: 0.58, blue: 0.22, alpha: 1).setFill()
dot.fill()

let text = "FYM" as NSString
let paragraph = NSMutableParagraphStyle()
paragraph.alignment = .center
let attrs: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 118, weight: .semibold),
    .foregroundColor: NSColor.white.withAlphaComponent(0.92),
    .paragraphStyle: paragraph
]
text.draw(in: NSRect(x: 0, y: 158, width: size, height: 150), withAttributes: attrs)

image.unlockFocus()

guard
    let tiff = image.tiffRepresentation,
    let bitmap = NSBitmapImageRep(data: tiff),
    let png = bitmap.representation(using: .png, properties: [:])
else {
    fatalError("Could not render app icon")
}

try png.write(to: URL(fileURLWithPath: outputPath))
