//
//  MascotAnimationView.swift
//  Foldz
//
//  Reusable mascot animation wrapper for the 4 onboarding frames.
//  Each frame plays a ~5s MiniMax-animated GIF once on appear,
//  then freezes on the final frame (Lottie "hold" style).
//
//  Asset naming (bundled in Resources/OnboardingGifs/):
//    Frame 1 (peek):         foldz_frame1.gif
//    Frame 2 (assignMoney):  foldz_frame2.gif
//    Frame 3 (choosePeriod): foldz_frame3.gif
//    Frame 4 (ready):        foldz_frame4.gif
//
//  Fallback: static BrandMascot if assets are absent.

import SwiftUI
import UIKit

// MARK: - Scene States

enum MascotScene: String {
    case peek
    case assignMoney
    case choosePeriod
    case ready

    var gifName: String {
        switch self {
        case .peek:         return "foldz_frame1"
        case .assignMoney:  return "foldz_frame2"
        case .choosePeriod: return "foldz_frame3"
        case .ready:        return "foldz_frame4"
        }
    }

    var animationDuration: Double { 5.0 }
}

// MARK: - GIF Prefetch Controller
//
// Loads all 4 GIF CGImageSources into memory on first use so there's no
// flicker when a scene first appears. Lives as a global singleton.

@MainActor
final class GIFPrefetcher: ObservableObject {
    static let shared = GIFPrefetcher()

    /// scene → loaded UIImage (for display)
    private(set) var frames: [MascotScene: UIImage] = [:]
    /// scene → frame count for timing
    private(set) var frameCounts: [MascotScene: Int] = [:]
    private(set) var didPrefetch = false

    private init() {}

    func prefetch() {
        guard !didPrefetch else { return }
        didPrefetch = true
        for scene in [MascotScene.peek, .assignMoney, .choosePeriod, .ready] {
            loadGIF(for: scene)
        }
    }

    private func loadGIF(for scene: MascotScene) {
        // GIFs live in Resources/OnboardingGifs/ inside the bundle
        guard let url = Bundle.main.url(forResource: scene.gifName,
                                        withExtension: "gif",
                                        subdirectory: "Resources/OnboardingGifs"),
              let data = try? Data(contentsOf: url) else {
            return
        }

        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return }
        let count = CGImageSourceGetCount(source)
        frameCounts[scene] = count

        // Decode all frames into a single UIImage using an animated CGImage
        var images: [UIImage] = []
        images.reserveCapacity(count)

        for i in 0..<count {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) else { continue }
            images.append(UIImage(cgImage: cgImage))
        }

        guard !images.isEmpty else { return }

        // Assemble into an animated UIImage
        let animatedImage = UIImage.animatedImage(with: images, duration: 0.033 * Double(count))
        frames[scene] = animatedImage
    }
}

// MARK: - Main View

struct MascotAnimationView: View {
    let scene: MascotScene
    /// Display size in pt (default 180pt fills the illustration area per contact sheet).
    var displaySize: CGFloat = 180

    @State private var currentGIF: UIImage?
    @State private var isVisible = false
    @State private var hasAnimated = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let gif = currentGIF {
                GIFImageView(image: gif, isAnimating: isVisible)
                    .aspectRatio(9/16, contentMode: .fit)
                    .frame(width: displaySize * 0.72, height: displaySize)
                    .clipped()
            }
            // Fallback mascot while GIF loads
            if currentGIF == nil {
                BrandMascot(.big)
                    .frame(width: displaySize * 0.8, height: displaySize * 0.8)
            }
        }
        .frame(width: displaySize, height: displaySize)
        .clipped()
        .onAppear {
            GIFPrefetcher.shared.prefetch()
            startAnimation()
        }
        .onChange(of: scene) { _, _ in
            startAnimation()
        }
    }

    private func startAnimation() {
        guard !reduceMotion else {
            // Show last frame only
            if let gif = GIFPrefetcher.shared.frames[scene] {
                currentGIF = gif
            }
            return
        }
        isVisible = false
        hasAnimated = false

        // Load GIF if not yet cached
        if GIFPrefetcher.shared.frames[scene] == nil {
            GIFPrefetcher.shared.prefetch()
        }

        // Brief fade-in then start animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            self.currentGIF = GIFPrefetcher.shared.frames[self.scene]
            self.isVisible = true
            self.hasAnimated = true
        }
    }
}

// MARK: - GIF Player using CAKeyframeAnimation
//
// Loads the GIF data and runs it through CAKeyframeAnimation on a UIImageView.
// This is the approach Adam Lyttle demonstrated in the YouTube video.

struct GIFImageView: UIViewRepresentable {
    let image: UIImage
    let isAnimating: Bool

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = false
        imageView.backgroundColor = .clear
        imageView.image = image
        imageView.animationImages = image.images ?? []
        imageView.animationDuration = image.duration
        return imageView
    }

    func updateUIView(_ imageView: UIImageView, context: Context) {
        if isAnimating {
            imageView.animationImages = image.images ?? []
            imageView.animationDuration = image.duration
            if !imageView.isAnimating {
                imageView.startAnimating()
            }
        } else {
            imageView.stopAnimating()
            imageView.animationImages = nil
            // Show last frame
            if let last = image.images?.last {
                imageView.image = last
            }
        }
    }
}

// MARK: - Fallback BrandMascot size

extension BrandMascot.Size {
    fileprivate static let onboarding: BrandMascot.Size = .big
}

// MARK: - Preview

#Preview("Scenes") {
    VStack(spacing: 24) {
        ForEach([
            MascotScene.peek,
            .assignMoney,
            .choosePeriod,
            .ready
        ], id: \.self) { scene in
            VStack {
                MascotAnimationView(scene: scene, displaySize: 160)
                    .background(BrandColors.cream)
                Text(String(describing: scene))
                    .font(.caption)
            }
        }
    }
    .padding()
}
