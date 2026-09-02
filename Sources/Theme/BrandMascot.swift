//
//  BrandMascot.swift
//  Foldz
//
//  The Foldz mascot — a sage coin with a friendly face. Used in 6 places:
//  app icon, empty state, loading state, "stuffed!" celebration, on-budget
//  nudge banner, and welcome screen.
//
//  Implementation: SwiftUI Canvas view. Lightweight, scales to any size with
//  no rasterization. The mascot is the single brand asset that ties the
//  whole app together.
//
//  Spec source: Claude Design Envelope Grid Demo (the CSS implementation),
//  transcribed to SwiftUI Canvas. The face proportions match the HTML
//  (eyes 11px / 11px at 64pt coin, etc.) so the mascot is recognizable in
//  both the marketing assets and the in-app UI.
//
//  v1.0 — 2026-07-30
//

import SwiftUI

struct BrandMascot: View {
    enum Size {
        case hero    // 220pt — marketing carousel, external assets
        case big     // 88pt  — welcome screen, "stuffed!" celebration
        case medium  // 70pt  — "stuffed!" inline, empty state
        case small   // 32pt  — nudge banner, list rows
        case icon    // 64pt  — for app icon background (mascot face only)
    }

    let size: Size
    /// If true, the mascot blinks every ~4 s when it first appears.
    /// The blink is a brief closed-eye moment — parents can trigger it
    /// on appear via a binding, or leave it to the internal timer.
    var animateBlink: Bool = false

    @State private var shouldBlink: Bool = false
    @State private var blinkTask: Task<Void, Never>?

    init(_ size: Size = .big, animateBlink: Bool = false) {
        self.size = size
        self.animateBlink = animateBlink
    }

    /// The point-size of the rendered coin. Larger sizes have more detail
    /// (eyebrows, blush); smaller sizes simplify.
    private var coinSize: CGFloat {
        switch size {
        case .hero:   return 200
        case .big:    return 84
        case .medium: return 66
        case .small:  return 32
        case .icon:   return 64
        }
    }

    /// Subtle idle-bob offset — the mascot gently floats up/down when not blinking.
    @State private var bobOffset: CGFloat = 0
    @State private var bobTask: Task<Void, Never>?

    /// Whether to render the "rich" detail pixels (eyebrows, blush, mouth).
    /// Small / icon sizes skip these for clarity.
    private var rendersRichDetail: Bool {
        size != .small && size != .icon
    }

    var body: some View {
        Canvas { context, size in
            // All coordinates are in the render-target's coordinate space.
            // We scaled the HTML design's 220pt layout to whatever size we got.
            let scale = size.width / 220.0

            // 1. Outer rim — the conic-gradient look (alternating dark/light).
            // The HTML uses `repeating-conic-gradient`; Canvas can't draw
            // conic gradients directly, so we approximate with stroked rings.
            let rimRect = CGRect(x: 12 * scale, y: 8 * scale,
                                  width: 196 * scale, height: 196 * scale)
            drawRim(in: context, rect: rimRect, scale: scale)

            // 2. Inner radial gradient — the mint-green face.
            let faceRect = CGRect(x: 23 * scale, y: 18 * scale,
                                  width: 174 * scale, height: 174 * scale)
            drawFace(in: context, rect: faceRect, scale: scale)

            // 3. The "shine" highlight (top-left of the coin).
            if rendersRichDetail {
                let shinePath = Path { p in
                    p.addEllipse(in: CGRect(
                        x: 35 * scale, y: 28 * scale,
                        width: 30 * scale, height: 18 * scale
                    ))
                }
                context.fill(shinePath, with: .color(.white.opacity(0.25)))
            }

            // 4. The "sparkle" — tiny diamond at top-right.
            if self.size == .hero || self.size == .big {
                let sparklePath = Path { p in
                    p.move(to: CGPoint(x: 104 * scale, y: 20 * scale))
                    p.addLine(to: CGPoint(x: 113 * scale, y: 29 * scale))
                    p.addLine(to: CGPoint(x: 104 * scale, y: 38 * scale))
                    p.addLine(to: CGPoint(x: 95 * scale, y: 29 * scale))
                    p.closeSubpath()
                }
                context.fill(sparklePath, with: .color(BrandColors.mascotFace.opacity(0.85)))
            }

            // 5. Eyebrows (only at rich-detail sizes).
            // Neutral/curious expression: horizontal brows, slightly raised.
            if rendersRichDetail {
                let eyebrowThickness: CGFloat = max(2, 4 * scale)
                let eyebrowColor = BrandColors.sageDeep.opacity(0.85)
                let leftBrow = Path { p in
                    p.move(to: CGPoint(x: 44 * scale, y: 56 * scale))
                    p.addLine(to: CGPoint(x: 62 * scale, y: 56 * scale))
                }
                context.stroke(leftBrow,
                               with: .color(eyebrowColor),
                               style: StrokeStyle(lineWidth: eyebrowThickness,
                                                   lineCap: .round))

                let rightBrow = Path { p in
                    p.move(to: CGPoint(x: 78 * scale, y: 56 * scale))
                    p.addLine(to: CGPoint(x: 96 * scale, y: 56 * scale))
                }
                context.stroke(rightBrow,
                               with: .color(eyebrowColor),
                               style: StrokeStyle(lineWidth: eyebrowThickness,
                                                   lineCap: .round))
            }

            // 6. Eyes — white circles with dark pupils (or closed slits when blinking).
            let eyeSize = rendersRichDetail ? CGSize(width: 24 * scale, height: 24 * scale)
                                              : CGSize(width: 11 * scale, height: 11 * scale)
            if shouldBlink {
                drawClosedEye(in: context,
                              leftCenter: CGPoint(x: 54 * scale, y: 78 * scale),
                              rightCenter: CGPoint(x: 88 * scale, y: 78 * scale),
                              width: eyeSize.width, height: eyeSize.height)
            } else {
                drawEye(in: context,
                        origin: CGPoint(x: 42 * scale, y: 66 * scale),
                        size: eyeSize,
                        scale: scale)
                drawEye(in: context,
                        origin: CGPoint(x: 76 * scale, y: 66 * scale),
                        size: eyeSize,
                        scale: scale)
            }

            // 7. Blush (only at rich-detail sizes).
            if rendersRichDetail {
                let blushColor = Color(brandHex: "#E8A5A5").opacity(0.55)
                let leftBlush = Path { p in
                    p.addEllipse(in: CGRect(x: 30 * scale, y: 80 * scale,
                                            width: 14 * scale, height: 8 * scale))
                }
                context.fill(leftBlush, with: .color(blushColor))

                let rightBlush = Path { p in
                    p.addEllipse(in: CGRect(x: 98 * scale, y: 80 * scale,
                                            width: 14 * scale, height: 8 * scale))
                }
                context.fill(rightBlush, with: .color(blushColor))
            }

            // 8. Mouth — the simple smile curve.
            let mouthWidth = rendersRichDetail ? 30 * scale : 14 * scale
            let mouthHeight = rendersRichDetail ? 18 * scale : 8 * scale
            let mouthPath = Path { p in
                p.move(to: CGPoint(x: 60 * scale, y: 88 * scale))
                p.addQuadCurve(
                    to: CGPoint(x: (60 + mouthWidth) * scale,
                                y: 88 * scale),
                    control: CGPoint(x: (60 + mouthWidth/2) * scale,
                                     y: (88 + mouthHeight) * scale)
                )
            }
            context.stroke(mouthPath,
                           with: .color(BrandColors.sageDeep),
                           style: StrokeStyle(lineWidth: max(2, 4 * scale),
                                               lineCap: .round))
        }
        .frame(width: coinSize, height: coinSize)
        .offset(y: bobOffset)
        .accessibilityLabel("Foldz mascot")
        .onAppear {
            startBobTimer()
            if animateBlink {
                startBlinkTimer()
            }
        }
        .onDisappear {
            blinkTask?.cancel()
            bobTask?.cancel()
        }
    }

    // MARK: - Idle bob animation

    private func startBobTimer() {
        bobTask?.cancel()
        bobTask = Task { @MainActor in
            while !Task.isCancelled {
                // Float up
                withAnimation(.easeInOut(duration: 1.8)) {
                    bobOffset = -3
                }
                try? await Task.sleep(nanoseconds: 1_800_000_000)
                // Float down
                withAnimation(.easeInOut(duration: 1.8)) {
                    bobOffset = 3
                }
                try? await Task.sleep(nanoseconds: 1_800_000_000)
            }
        }
    }

    // MARK: - Blink timer

    private func startBlinkTimer() {
        blinkTask?.cancel()
        blinkTask = Task { @MainActor in
            // Wait a couple of seconds before first blink so it feels natural.
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            while !Task.isCancelled {
                shouldBlink = true
                // Hold eyes closed briefly.
                try? await Task.sleep(nanoseconds: 150_000_000)
                shouldBlink = false
                // Blink every ~4 s.
                try? await Task.sleep(nanoseconds: 3_850_000_000)
            }
        }
    }

    // MARK: - Drawing helpers

    private func drawRim(in context: GraphicsContext, rect: CGRect, scale: CGFloat) {
        // The rim is alternating dark/light "rays"—simplified as concentric
        // rings in Canvas. This is an approximation of the CSS conic-gradient;
        // the visual density is the same at small sizes.
        let outerColor = BrandColors.mascotEdge
        let innerColor = BrandColors.sageAccent
        let ringCount = 20
        let ringWidth = (rect.width / CGFloat(ringCount))

        // Clip all rings to the coin's circular outline.
        context.drawLayer { layer in
            layer.clip(to: Path(ellipseIn: rect))
            for i in 0..<ringCount {
                let isOuter = i % 2 == 0
                let color = isOuter ? outerColor : innerColor
                let ringPath = Path { p in
                    let offset = CGFloat(i) * ringWidth
                    p.addRect(CGRect(
                        x: rect.minX + offset,
                        y: rect.minY,
                        width: ringWidth + 0.5, // overlap to avoid hairlines
                        height: rect.height
                    ))
                }
                layer.fill(ringPath, with: .color(color))
            }
        }
    }

    private func drawFace(in context: GraphicsContext, rect: CGRect, scale: CGFloat) {
        // Radial gradient: #7DC29B (top-left) → #4A8C6F (mid) → #3E7A5E (bottom).
        let center = CGPoint(x: rect.minX + rect.width * 0.35,
                             y: rect.minY + rect.height * 0.28)
        let radius = rect.width / 2 + 8 * scale
        let gradient = Gradient(stops: [
            .init(color: BrandColors.mascotCenter, location: 0.0),
            .init(color: BrandColors.sageAccent,  location: 0.55),
            .init(color: BrandColors.mascotEdge,  location: 1.0)
        ])
        context.fill(
            Path(ellipseIn: rect),
            with: .radialGradient(gradient,
                                  center: center,
                                  startRadius: 0,
                                  endRadius: radius)
        )

        // Inner shadow (bottom): gives the coin its dimensionality.
        let bottomShadow = Path { p in
            p.addRect(CGRect(x: rect.minX,
                             y: rect.maxY - 18 * scale,
                             width: rect.width,
                             height: 18 * scale))
        }
        context.fill(bottomShadow, with: .color(.black.opacity(0.18)))

        // Inner highlight (top): gives the coin its shine.
        let topHighlight = Path { p in
            p.addRect(CGRect(x: rect.minX,
                             y: rect.minY,
                             width: rect.width,
                             height: 8 * scale))
        }
        context.fill(topHighlight, with: .color(.white.opacity(0.20)))
    }

    private func drawEye(in context: GraphicsContext, origin: CGPoint, size: CGSize, scale: CGFloat) {
        // White sclera.
        let sclera = Path { p in
            p.addEllipse(in: CGRect(origin: origin, size: size))
        }
        context.fill(sclera, with: .color(BrandColors.mascotFace))

        // Dark pupil (offset down-left, ~50% of sclera).
        let pupilDiameter = size.width * 0.5
        let pupilOffset = CGPoint(x: origin.x + size.width * 0.25,
                                  y: origin.y + size.height * 0.25)
        let pupil = Path { p in
            p.addEllipse(in: CGRect(
                x: pupilOffset.x,
                y: pupilOffset.y,
                width: pupilDiameter,
                height: pupilDiameter
            ))
        }
        context.fill(pupil, with: .color(BrandColors.sageDeep))

        // Tiny white catchlight (top-right of pupil).
        let catchlightDiameter = size.width * 0.17
        let catchlight = Path { p in
            p.addEllipse(in: CGRect(
                x: origin.x + size.width * 0.62,
                y: origin.y + size.height * 0.20,
                width: catchlightDiameter,
                height: catchlightDiameter
            ))
        }
        context.fill(catchlight, with: .color(.white))
    }

    /// Draws a single closed eye as a downward-curving arc (lid over the eye socket).
    private func drawClosedEye(in context: GraphicsContext,
                               leftCenter: CGPoint,
                               rightCenter: CGPoint,
                               width: CGFloat,
                               height: CGFloat) {
        let lineWidth = max(2, height * 0.4)
        let color = BrandColors.sageDeep

        // Left eye — arc from left to right.
        let leftArc = Path { p in
            p.move(to: CGPoint(x: leftCenter.x - width / 2, y: leftCenter.y))
            p.addQuadCurve(
                to: CGPoint(x: leftCenter.x + width / 2, y: leftCenter.y),
                control: CGPoint(x: leftCenter.x, y: leftCenter.y + height / 2)
            )
        }
        context.stroke(leftArc, with: .color(color),
                       style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

        // Right eye.
        let rightArc = Path { p in
            p.move(to: CGPoint(x: rightCenter.x - width / 2, y: rightCenter.y))
            p.addQuadCurve(
                to: CGPoint(x: rightCenter.x + width / 2, y: rightCenter.y),
                control: CGPoint(x: rightCenter.x, y: rightCenter.y + height / 2)
            )
        }
        context.stroke(rightArc, with: .color(color),
                       style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
    }
}

// MARK: - Previews

#Preview("Sizes") {
    VStack(spacing: 24) {
        BrandMascot(.hero)
        BrandMascot(.big)
        BrandMascot(.medium)
        BrandMascot(.small)
    }
    .padding(40)
    .background(BrandColors.cream)
}
