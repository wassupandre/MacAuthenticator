// Gera o ícone do app (AppIcon 1024x1024 PNG) com o mesmo desenho do
// cadeado-maçã usado na barra de menus. Usado pelo build.sh:
//   swift make_icon.swift saida.png
import Cocoa

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.png"
let canvas: CGFloat = 1024

guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: Int(canvas), pixelsHigh: Int(canvas),
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
) else { fatalError("Falha ao criar bitmap") }

NSGraphicsContext.saveGraphicsState()
let ctx = NSGraphicsContext(bitmapImageRep: rep)!
NSGraphicsContext.current = ctx
let cg = ctx.cgContext

// Coordenadas com origem no topo (igual ao NSImage flipped do app)
cg.translateBy(x: 0, y: canvas)
cg.scaleBy(x: 1, y: -1)

// 1. Fundo no grid padrão de ícones do macOS (824pt com margem de 100pt)
let bgRect = NSRect(x: 100, y: 100, width: 824, height: 824)
let bg = NSBezierPath(roundedRect: bgRect, xRadius: 185, yRadius: 185)

// Sombra suave
NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
shadow.shadowBlurRadius = 24
shadow.shadowOffset = NSSize(width: 0, height: 10)
shadow.set()
NSColor(calibratedWhite: 0.12, alpha: 1).setFill()
bg.fill()
NSGraphicsContext.restoreGraphicsState()

// Gradiente escuro (grafite)
let gradient = NSGradient(
    starting: NSColor(calibratedRed: 0.24, green: 0.25, blue: 0.28, alpha: 1),
    ending: NSColor(calibratedRed: 0.07, green: 0.07, blue: 0.09, alpha: 1)
)!
gradient.draw(in: bg, angle: 90)

// 2. Glifo do cadeado-maçã (mesma geometria de makeStatusBarIcon)
let glyph: CGFloat = 560
let ox = (canvas - glyph) / 2
let oy = (canvas - glyph) / 2 + 10
let w = glyph, h = glyph
func P(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: ox + x, y: oy + y) }

NSColor.white.setFill()
NSColor.white.setStroke()

let bodyPoints: [(CGFloat, CGFloat)] = [
    (0.1961, 0.3333), (0.1569, 0.3824), (0.1275, 0.4510), (0.1275, 0.4804),
    (0.1176, 0.4902), (0.1176, 0.6176), (0.1275, 0.6275), (0.1275, 0.6765),
    (0.1569, 0.7647), (0.2059, 0.8627), (0.2647, 0.9412), (0.3137, 0.9804),
    (0.3431, 0.9902), (0.3725, 0.9902), (0.4608, 0.9510), (0.5588, 0.9510),
    (0.6176, 0.9804), (0.7059, 0.9804), (0.7255, 0.9706), (0.8137, 0.8725),
    (0.8725, 0.7451), (0.7745, 0.6569), (0.7451, 0.5784), (0.7549, 0.4706),
    (0.7745, 0.4314), (0.8431, 0.3627), (0.8431, 0.3529), (0.7745, 0.2941),
    (0.7157, 0.2745), (0.6275, 0.2745), (0.5000, 0.3235), (0.3725, 0.2745),
    (0.3137, 0.2745), (0.2549, 0.2941)
]
// No tamanho grande o polígono fica facetado: suaviza com spline Catmull-Rom fechada
// Remove pontos quase duplicados (degraus do traçado pixelado) antes de suavizar
let cleaned = bodyPoints.enumerated().filter { i, pt in
    let prev = bodyPoints[(i - 1 + bodyPoints.count) % bodyPoints.count]
    return hypot(pt.0 - prev.0, pt.1 - prev.1) > 0.02
}.map { $0.element }
let pts = cleaned.map { P($0.0 * w, $0.1 * h) }
let body = NSBezierPath()
body.move(to: pts[0])
let n = pts.count
for i in 0..<n {
    let p0 = pts[(i - 1 + n) % n], p1 = pts[i], p2 = pts[(i + 1) % n], p3 = pts[(i + 2) % n]
    let c1 = NSPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
    let c2 = NSPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
    body.curve(to: p2, controlPoint1: c1, controlPoint2: c2)
}
body.close()
body.fill()

let cx = 0.5025 * w, cy = 0.1740 * h, r = 0.1446 * w
let k = 0.55228475 * r
let yBottom = 0.2500 * h
let shackle = NSBezierPath()
shackle.lineWidth = 0.062 * w
shackle.lineCapStyle = .butt
shackle.move(to: P(cx - r, yBottom))
shackle.line(to: P(cx - r, cy))
shackle.curve(to: P(cx, cy - r), controlPoint1: P(cx - r, cy - k), controlPoint2: P(cx - k, cy - r))
shackle.curve(to: P(cx + r, cy), controlPoint1: P(cx + k, cy - r), controlPoint2: P(cx + r, cy - k))
shackle.line(to: P(cx + r, yBottom))
shackle.stroke()

NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else { fatalError("Falha ao gerar PNG") }
try png.write(to: URL(fileURLWithPath: out))
print("Ícone gerado: \(out)")
