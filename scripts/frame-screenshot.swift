// Draws the iPhone Xs Max frame around simulator screenshots, the way the
// Simulator window shows it: Xcode's own frame artwork (DeviceKit chrome
// "phone2"), the screen's rounded corners and notch, and the side buttons.
// The artwork is read from the Xcode install, not copied into the repo.
//
//   swift scripts/frame-screenshot.swift <out-dir> <screenshot.png>...
//
// Screenshots are 1242×2688 (the Xs Max at @3x). Output is drawn at @2x:
// 980×1908 px, with a transparent background.

import AppKit

let chromeDir = "/Library/Developer/DeviceKit/Chrome/phone2.devicechrome/Contents/Resources"
let deviceDir = "/Library/Developer/CoreSimulator/Profiles/DeviceTypes/iPhone Xs Max.simdevicetype/Contents/Resources"
let maskName = "92FAD0AB-92B1-4B31-8139-CA5C342FA022"   // profile.plist: framebufferMask

// Sizes in points, from chrome.json and the device profile.
let screen = CGSize(width: 414, height: 896)
let bezel: CGFloat = 29          // sizing: left/right/top/bottom width
let padding: CGFloat = 9         // devicePadding, room for the buttons
let corner: CGFloat = 92         // the corner pieces are 92×92
let buttonOut: CGFloat = 4       // how far a button sticks out of the frame
let scale: CGFloat = 2

func pdf(_ path: String) -> NSImage {
    guard let image = NSImage(contentsOfFile: path) else {
        FileHandle.standardError.write("Missing \(path). Is Xcode installed with the iOS simulator?\n".data(using: .utf8)!)
        exit(1)
    }
    return image
}
func chrome(_ name: String) -> NSImage { pdf("\(chromeDir)/\(name).pdf") }

let args = CommandLine.arguments.dropFirst()
guard args.count >= 2 else {
    print("usage: swift scripts/frame-screenshot.swift <out-dir> <screenshot.png>...")
    exit(2)
}
let outDir = URL(fileURLWithPath: args.first!)
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

let canvas = CGSize(width: screen.width + 2 * (bezel + padding), height: screen.height + 2 * bezel)
let body = CGRect(x: padding, y: 0, width: screen.width + 2 * bezel, height: canvas.height)
let screenRect = body.insetBy(dx: bezel, dy: bezel)

// The screen mask: opaque where the display is, clear in the corners and notch.
let mask = pdf("\(deviceDir)/\(maskName).pdf")
let sensorBar = pdf("\(deviceDir)/sensor_bar_class_02.pdf")

/// AppKit's origin is bottom left; chrome.json measures from the top.
func fromTop(_ y: CGFloat, height: CGFloat) -> CGFloat { canvas.height - y - height }

func draw(_ input: URL) throws {
    guard let shot = NSImage(contentsOf: input) else { throw CocoaError(.fileReadCorruptFile) }
    let px = (Int(canvas.width * scale), Int(canvas.height * scale))
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px.0, pixelsHigh: px.1,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = canvas                     // draw in points
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSGraphicsContext.current?.imageInterpolation = .high

    // Side buttons, behind the frame (onTop: false), at chrome.json's heights.
    let buttons: [(String, CGFloat, Bool)] = [
        ("Mute BTN", 147, true), ("Vol BTN", 217, true), ("Vol BTN", 306, true), ("X_Power BTN", 240, false),
    ]
    for (name, y, left) in buttons {
        let image = chrome(name)
        let x = left ? body.minX - buttonOut : body.maxX + buttonOut - image.size.width
        image.draw(in: CGRect(x: x, y: fromTop(y, height: image.size.height), width: image.size.width, height: image.size.height))
    }

    // The frame: four corners and four stretched edges.
    let edge = corner
    chrome("Phone TL").draw(in: CGRect(x: body.minX, y: body.maxY - corner, width: corner, height: corner))
    chrome("Phone TR").draw(in: CGRect(x: body.maxX - corner, y: body.maxY - corner, width: corner, height: corner))
    chrome("Phone BL").draw(in: CGRect(x: body.minX, y: body.minY, width: corner, height: corner))
    chrome("Phone BR").draw(in: CGRect(x: body.maxX - corner, y: body.minY, width: corner, height: corner))
    chrome("PhoneTop").draw(in: CGRect(x: body.minX + corner, y: body.maxY - edge, width: body.width - 2 * corner, height: edge))
    chrome("PhoneBase").draw(in: CGRect(x: body.minX + corner, y: body.minY, width: body.width - 2 * corner, height: edge))
    chrome("PhoneLeft").draw(in: CGRect(x: body.minX, y: body.minY + corner, width: edge, height: body.height - 2 * corner))
    chrome("PhoneRight").draw(in: CGRect(x: body.maxX - edge, y: body.minY + corner, width: edge, height: body.height - 2 * corner))

    // The screenshot, cut to the display's shape, then the sensor housing in the notch.
    // Drawn into its own bitmap at the output scale, so the mask only cuts the screenshot.
    let screenRep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(screen.width * scale), pixelsHigh: Int(screen.height * scale),
                                     bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                     colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    screenRep.size = screen
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: screenRep)
    NSGraphicsContext.current?.imageInterpolation = .high
    shot.draw(in: CGRect(origin: .zero, size: screen))
    mask.draw(in: CGRect(origin: .zero, size: screen), from: .zero, operation: .destinationIn, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()
    screenRep.draw(in: screenRect)
    sensorBar.draw(in: CGRect(x: screenRect.midX - sensorBar.size.width / 2, y: screenRect.maxY - sensorBar.size.height,
                              width: sensorBar.size.width, height: sensorBar.size.height))

    NSGraphicsContext.restoreGraphicsState()
    let out = outDir.appending(path: input.lastPathComponent)
    try rep.representation(using: .png, properties: [:])!.write(to: out)
    print(out.path)
}

for path in args.dropFirst() { try draw(URL(fileURLWithPath: path)) }
