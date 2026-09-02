//
//  MascotPose.swift
//  Foldz
//
//  Placeholder mascot illustrations for non-standard poses.
//  These use SwiftUI shapes + the BrandMascot canvas coin.
//  Replace with actual illustrations from J once provided.
//
//  Pose types:
//  - calendar: mascot holding a calendar (Rhythm screen)
//  - envelopeHeart: mascot holding an envelope with a heart (empty state)
//  - celebrating: mascot celebrating with arms raised (completion screen)
//
//  v1.0 — 2026-08-31
//

import SwiftUI

// MARK: - Mascot Pose Container

struct MascotPose: View {
    enum Pose {
        case calendar
        case envelopeHeart
        case celebrating
    }

    let pose: Pose
    let size: CGFloat

    var body: some View {
        switch pose {
        case .calendar:
            MascotHoldingCalendar(size: size)
        case .envelopeHeart:
            MascotHoldingEnvelopeHeart(size: size)
        case .celebrating:
            MascotCelebrating(size: size)
        }
    }
}

// MARK: - Mascot Holding Calendar

struct MascotHoldingCalendar: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            // Mascot body (simplified coin)
            BrandMascot(.big)

            // Calendar — positioned at bottom-right of mascot
            calendarIcon
                .offset(x: size * 0.25, y: size * 0.2)
        }
        .frame(width: size, height: size)
    }

    private var calendarIcon: some View {
        VStack(spacing: 2) {
            // Calendar header
            RoundedRectangle(cornerRadius: 3)
                .fill(BrandColors.cream)
                .frame(width: 40, height: 10)

            // Calendar grid (3 rows of dots)
            VStack(spacing: 3) {
                HStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { _ in dot }
                }
                HStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { _ in dot }
                }
                HStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { _ in dot }
                }
            }
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(BrandColors.sage)
        )
    }

    private var dot: some View {
        Circle()
            .fill(BrandColors.cream.opacity(0.8))
            .frame(width: 6, height: 6)
    }
}

// MARK: - Mascot Holding Envelope with Heart

struct MascotHoldingEnvelopeHeart: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            BrandMascot(.big)

            // Envelope with heart — positioned at bottom-left
            envelopeIcon
                .offset(x: -size * 0.25, y: size * 0.2)
        }
        .frame(width: size, height: size)
    }

    private var envelopeIcon: some View {
        ZStack {
            // Envelope body
            RoundedRectangle(cornerRadius: 6)
                .fill(BrandColors.envelopeTan)
                .frame(width: 44, height: 32)

            // Heart on envelope
            Image(systemName: "heart.fill")
                .font(.system(size: 18))
                .foregroundColor(BrandColors.overBudget.opacity(0.7))
                .offset(y: -2)
        }
    }
}

// MARK: - Mascot Celebrating

struct MascotCelebrating: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            BrandMascot(.big)

            // Confetti particles
            ForEach(0..<8, id: \.self) { i in
                ConfettiParticle(index: i)
                    .offset(
                        x: cos(Double(i) * .pi / 4) * size * 0.4,
                        y: sin(Double(i) * .pi / 4) * size * 0.35 - size * 0.1
                    )
            }

            // "arms up" — two small rounded rects at upper sides
            HStack(spacing: size * 0.35) {
                armUp
                armUp
            }
        }
        .frame(width: size, height: size)
    }

    private var armUp: some View {
        Capsule()
            .fill(BrandColors.mascotEdge)
            .frame(width: 8, height: 20)
            .rotationEffect(.degrees(-30))
    }
}

struct ConfettiParticle: View {
    let index: Int
    @State private var offset: CGFloat = 0

    private let colors: [Color] = [
        BrandColors.sage,
        BrandColors.overBudget,
        BrandColors.sageAccent,
        BrandColors.cream,
        BrandColors.mascotCenter
    ]

    var body: some View {
        Circle()
            .fill(colors[index % colors.count])
            .frame(width: 8, height: 8)
            .offset(y: offset)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 1.5)
                    .repeatForever(autoreverses: true)
                    .delay(Double(index) * 0.15)
                ) {
                    offset = -10
                }
            }
    }
}

// MARK: - Brand color for envelope tan (not in BrandColors yet)

extension BrandColors {
    /// Envelope card surface — warm tan for illustrated envelope elements.
    static let envelopeTan = Color(brandHex: "#E6D6B8")
}

// MARK: - Previews

#Preview("Calendar") {
    MascotPose(pose: .calendar, size: 200)
        .padding()
        .background(BrandColors.cream)
}

#Preview("Envelope Heart") {
    MascotPose(pose: .envelopeHeart, size: 200)
        .padding()
        .background(BrandColors.cream)
}

#Preview("Celebrating") {
    MascotPose(pose: .celebrating, size: 200)
        .padding()
        .background(BrandColors.cream)
}
