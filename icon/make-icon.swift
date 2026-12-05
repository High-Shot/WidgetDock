// Draws the WidgetDock app icon: a dock bar holding a stats ring and two app tiles.
// Run: swift icon/make-icon.swift icon/icon-1024.png
import AppKit

let px: CGFloat = 1024
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon-1024.png"
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: Int(px), height: Int(px), bitsPerComponent: 8, bytesPerRow: 0,
                    space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a)
}
func rounded(_ r: CGRect, _ radius: CGFloat) -> CGPath { CGPath(roundedRect: r, cornerWidth: radius, cornerHeight: radius, transform: nil) }
func fillGradient(_ path: CGPath, _ colors: [CGColor], from: CGPoint, to: CGPoint) {
    ctx.saveGState(); ctx.addPath(path); ctx.clip()
    ctx.drawLinearGradient(CGGradient(colorsSpace: cs, colors: colors as CFArray, locations: nil)!, start: from, end: to, options: [])
    ctx.restoreGState()
}

// Apple's icon grid: an 824pt rounded square centred in 1024, with a soft drop shadow.
let body = CGRect(x: 100, y: 100, width: 824, height: 824)
let bodyPath = rounded(body, 185)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: rgb(0x000000, 0.35))
ctx.addPath(bodyPath); ctx.setFillColor(rgb(0x111827)); ctx.fillPath()
ctx.restoreGState()
fillGradient(bodyPath, [rgb(0x2A3A5C), rgb(0x121826)], from: CGPoint(x: 512, y: 924), to: CGPoint(x: 512, y: 100))
// A faint glow where the bar sits, like light on a desk.
ctx.saveGState(); ctx.addPath(bodyPath); ctx.clip()
ctx.drawRadialGradient(CGGradient(colorsSpace: cs, colors: [rgb(0x5AC8FA, 0.22), rgb(0x5AC8FA, 0)] as CFArray, locations: nil)!,
                       startCenter: CGPoint(x: 512, y: 330), startRadius: 0, endCenter: CGPoint(x: 512, y: 330), endRadius: 430, options: [])
ctx.restoreGState()

// The bar.
let bar = CGRect(x: 172, y: 262, width: 680, height: 236)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 30, color: rgb(0x000000, 0.45))
ctx.addPath(rounded(bar, 68)); ctx.setFillColor(rgb(0x2B3446)); ctx.fillPath()
ctx.restoreGState()
fillGradient(rounded(bar, 68), [rgb(0xFFFFFF, 0.20), rgb(0xFFFFFF, 0.08)], from: CGPoint(x: 512, y: bar.maxY), to: CGPoint(x: 512, y: bar.minY))
ctx.addPath(rounded(bar.insetBy(dx: 2, dy: 2), 66)); ctx.setStrokeColor(rgb(0xFFFFFF, 0.28)); ctx.setLineWidth(4); ctx.strokePath()

// Contents: a stats ring, then two app tiles.
let cy = bar.midY
let tile: CGFloat = 150
// Ring
let ringCenter = CGPoint(x: bar.minX + 48 + tile / 2, y: cy)
ctx.setLineWidth(26); ctx.setLineCap(.round)
ctx.addArc(center: ringCenter, radius: 56, startAngle: 0, endAngle: .pi * 2, clockwise: false)
ctx.setStrokeColor(rgb(0xFFFFFF, 0.16)); ctx.strokePath()
ctx.addArc(center: ringCenter, radius: 56, startAngle: .pi / 2, endAngle: .pi / 2 - .pi * 1.45, clockwise: true)
ctx.setStrokeColor(rgb(0xFF9F0A)); ctx.strokePath()
// App tiles
func appTile(_ x: CGFloat, _ top: UInt32, _ bottom: UInt32) {
    let r = CGRect(x: x, y: cy - tile / 2, width: tile, height: tile)
    fillGradient(rounded(r, 38), [rgb(top), rgb(bottom)], from: CGPoint(x: r.midX, y: r.maxY), to: CGPoint(x: r.midX, y: r.minY))
    fillGradient(rounded(r.insetBy(dx: 0, dy: 0), 38), [rgb(0xFFFFFF, 0.25), rgb(0xFFFFFF, 0)], from: CGPoint(x: r.midX, y: r.maxY), to: CGPoint(x: r.midX, y: r.midY))
}
let gap: CGFloat = 46
appTile(ringCenter.x + tile / 2 + gap, 0x5AC8FA, 0x0A84FF)
appTile(ringCenter.x + tile / 2 + gap * 2 + tile, 0x5EE38A, 0x22B04B)
// Running-app dot under the blue tile
ctx.setFillColor(rgb(0xFFFFFF, 0.85))
ctx.fillEllipse(in: CGRect(x: ringCenter.x + tile / 2 + gap + tile / 2 - 9, y: bar.minY + 16, width: 18, height: 18))

let img = ctx.makeImage()!
let rep = NSBitmapImageRep(cgImage: img)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
