//
//  OnboardingCarouselView.swift
//  Foldz
//
//  4-page swipeable onboarding matching the contact sheet.
//  Each page: mascot animation + headline + subtext + Next/Let's go button.
//  Mascot animations are semantic FoldzMascotAsset values reused across the app.
//

import SwiftUI

// MARK: - Asset Mapping

/// Maps old MascotScene (still used in onboarding page config) → new FoldzMascotAsset
private func asset(for scene: MascotScene) -> FoldzMascotAsset {
    switch scene {
    case .peek:         return .peek
    case .assignMoney:  return .assign
    case .choosePeriod: return .rhythm
    case .ready:        return .ready
    }
}

// MARK: - Page Data

struct OnboardingPage {
    let headline: String
    let subtext: String
    let scene: MascotScene
    let isLastPage: Bool
}

private let pages: [OnboardingPage] = [
    OnboardingPage(
        headline: "Know what's left\nbefore you spend.",
        subtext: "See what's available in each envelope so you can spend with purpose.",
        scene: .peek,
        isLastPage: false
    ),
    OnboardingPage(
        headline: "Give your money somewhere to belong.",
        subtext: "Put every dollar in its place so your plan is easy to follow.",
        scene: .assignMoney,
        isLastPage: false
    ),
    OnboardingPage(
        headline: "Pick your budgeting rhythm.",
        subtext: "Choose what works for you and stick to it with ease.",
        scene: .choosePeriod,
        isLastPage: false
    ),
    OnboardingPage(
        headline: "You're ready.",
        subtext: "Your envelopes are set up. Now let's make progress together.",
        scene: .ready,
        isLastPage: true
    ),
]

// MARK: - Font Helpers

private struct AppFont {
    // Headlines: Merriweather SemiBold (approved serif for headings)
    static func heading(_ size: CGFloat) -> Font {
        Font.custom("Merriweather-SemiBold", size: size)
    }
    // Body/subtext: Inter Regular (approved sans-serif per spec)
    static func body(_ size: CGFloat) -> Font {
        Font.custom("Inter-Regular", size: size)
    }
    // Button: Inter Medium
    static func button(_ size: CGFloat) -> Font {
        Font.custom("Inter-Medium", size: size)
    }
}

// MARK: - Carousel View

struct OnboardingCarouselView: View {
    @State private var currentPage = 0
    @Environment(\.colorScheme) private var colorScheme
    let onComplete: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let screenW = geometry.size.width
            let safeTop = geometry.safeAreaInsets.top

            ZStack {
                // Solid cream background — no gradient seams
                Color(red: 248/255, green: 243/255, blue: 232/255)
                    .ignoresSafeArea()

                // ── Main content: VStack handles spacing, no overlap ──
                VStack(spacing: 0) {
                    Spacer()

                    // ── Mascot: ~28% from top, centered ──
                    let mascotHeight: CGFloat = geometry.size.height * 0.34
                    FoldzMascotAnimation(asset: asset(for: pages[currentPage].scene))
                        .frame(height: mascotHeight)

                    // ── Headline: Merriweather SemiBold, fixed-height box locks baseline across all frames ──
                    Text(pages[currentPage].headline)
                        .font(AppFont.heading(36))
                        .foregroundColor(Color(red: 31/255, green: 58/255, blue: 43/255, opacity: 1.0))
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .frame(maxWidth: .infinity, maxHeight: 80, alignment: .center)
                        .padding(.top, geometry.size.height * 0.05)

                    // ── Subtext: Inter Regular, no background, no line box ──
                    Text(pages[currentPage].subtext)
                        .font(AppFont.body(15))
                        .foregroundColor(Color(red: 107/255, green: 111/255, blue: 114/255, opacity: 1.0))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .padding(.bottom, 16)

                    // ── Dots ──
                    HStack(spacing: 24) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage
                                    ? Color(red: 31/255, green: 58/255, blue: 43/255, opacity: 1.0)
                                    : Color(red: 197/255, green: 192/255, blue: 184/255, opacity: 1.0))
                                .frame(width: 8, height: 8)
                        }
                    }
                    .padding(.bottom, geometry.size.height * 0.03)

                    // ── Button: fixed 56pt height, anchored above home indicator ──
                    let buttonHeight: CGFloat = 56
                    Button {
                        if currentPage < pages.count - 1 {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage += 1
                            }
                        } else {
                            onComplete()
                        }
                    } label: {
                        Text(pages[currentPage].isLastPage ? "Let's go" : "Next")
                            .font(AppFont.button(17))
                            .foregroundColor(.white)
                            .frame(width: screenW - 64, height: buttonHeight)
                            .background(pages[currentPage].isLastPage
                                ? Color(red: 111/255, green: 162/255, blue: 131/255, opacity: 1.0)  // sage #6FA283
                                : Color(red: 31/255, green: 58/255, blue: 43/255, opacity: 1.0))  // dark green #1E4D3A
                            .cornerRadius(16)
                    }
                    .padding(.bottom, safeTop > 0 ? 34 : 24)

                    Spacer()
                        .frame(height: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .gesture(
                DragGesture(minimumDistance: 30, coordinateSpace: .local)
                    .onEnded { value in
                        let horiz = value.translation.width
                        let vert = value.translation.height
                        // Only trigger if horizontal swipe dominates
                        if abs(horiz) > abs(vert) {
                            if horiz > 0 && currentPage > 0 {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentPage -= 1
                                }
                            } else if horiz < 0 && currentPage < pages.count - 1 {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentPage += 1
                                }
                            }
                        }
                    }
            )
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingCarouselView(onComplete: {})
}
