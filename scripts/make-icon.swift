// Renders the app icon: a white dumbbell on the design's blue. 1024 px, opaque.
// Usage: swift scripts/make-icon.swift WorkoutTracker/Assets.xcassets/AppIcon.appiconset/AppIcon.png
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let size = 1024
let s = CGFloat(size)
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                    space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

func rgb(_ hex: UInt32) -> CGColor {
    CGColor(colorSpace: space, components: [
        CGFloat((hex >> 16) & 0xff) / 255, CGFloat((hex >> 8) & 0xff) / 255, CGFloat(hex & 0xff) / 255, 1,
    ])!
}

// The accent blue, deepening to the design's navy toward the bottom right.
let fill = CGGradient(colorsSpace: space, colors: [rgb(0x1E86DA), rgb(0x1475C5), rgb(0x0A3C64)] as CFArray,
                      locations: [0, 0.45, 1])!
ctx.drawLinearGradient(fill, start: CGPoint(x: 0, y: s), end: CGPoint(x: s, y: 0), options: [])

func block(_ cx: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) {
    let rect = CGRect(x: cx - w / 2, y: s / 2 - h / 2, width: w, height: h)
    ctx.addPath(CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil))
    ctx.fillPath()
}

ctx.setFillColor(rgb(0xFFFFFF))
block(512, 560, 56, 28)                    // bar
for side: CGFloat in [-1, 1] {
    block(512 + side * 180, 96, 420, 30)   // inner plates
    block(512 + side * 282, 76, 290, 26)   // outer plates
    block(512 + side * 350, 44, 96, 18)    // collars
}

let url = URL(fileURLWithPath: CommandLine.arguments[1])
let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
CGImageDestinationFinalize(dest)
print("Wrote \(url.path)")
