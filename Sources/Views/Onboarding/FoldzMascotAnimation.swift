//
//  FoldzMascotAnimation.swift
//  Foldz
//
//  Reusable mascot animation player — one component for all 4 semantic animations.
//  Plays the MP4 once on appear, then holds the final video frame.
//  Falls back to a static reference PNG when Reduce Motion is enabled.
//
//  Asset structure:
//    Resources/Mascot/Video/mascot_peek.mp4     → Onboarding 1 + Empty state
//    Resources/Mascot/Video/mascot_assign.mp4  → Onboarding 2
//    Resources/Mascot/Video/mascot_rhythm.mp4   → Onboarding 3
//    Resources/Mascot/Video/mascot_ready.mp4    → Onboarding 4 + rare completion
//
//  References (static fallback / Reduce Motion):
//    Resources/Mascot/References/mascot_peek.png
//    Resources/Mascot/References/mascot_assign.png
//    Resources/Mascot/References/mascot_rhythm.png
//    Resources/Mascot/References/mascot_ready.png
//

import SwiftUI
import AVFoundation
import UIKit

// MARK: - Semantic Asset ID

enum FoldzMascotAsset: String, CaseIterable {
    case peek   // Onboarding 1 + Empty state
    case assign // Onboarding 2
    case rhythm // Onboarding 3
    case ready  // Onboarding 4 + rare completion

    var videoName: String { "mascot_\(rawValue).mp4" }
    var referenceImageName: String { "mascot_\(rawValue).png" }
    var videoSubdirectory: String { "Mascot/Video" }
    var referenceSubdirectory: String { "Mascot/References" }
}

// MARK: - Video Player (AVPlayerViewController)

struct FoldzMascotVideoPlayer: UIViewRepresentable {
    let asset: FoldzMascotAsset
    let onPlaybackEnded: () -> Void

    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        view.backgroundColor = .clear
        view.playerLayer.videoGravity = .resizeAspectFill
        configure(view, context: context)
        return view
    }

    func updateUIView(_ view: PlayerView, context: Context) {
        guard context.coordinator.asset != asset else { return }
        configure(view, context: context)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onPlaybackEnded: onPlaybackEnded)
    }

    private func configure(_ view: PlayerView, context: Context) {
        NotificationCenter.default.removeObserver(context.coordinator)
        view.playWhenVisible = nil

        guard let url = Bundle.main.foldzMascotResourceURL(
            named: asset.videoName,
            subdirectory: asset.videoSubdirectory
        ) else {
            print("[FoldzMascotAnimation] ERROR: video not found at Resources/Mascot/Video/\(asset.videoName)")
            view.playerLayer.player = nil
            context.coordinator.player = nil
            return
        }

        let player = AVPlayer(url: url)
        player.isMuted = true
        player.actionAtItemEnd = .pause
        context.coordinator.player = player
        view.playerLayer.player = player
        view.playWhenVisible = { [player] in
            player.seek(to: .zero)
            player.play()
        }

        context.coordinator.asset = asset
        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.playerDidFinish),
            name: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem
        )

        #if DEBUG
        print("[FoldzMascotAnimation] Playing \(asset.videoName) from \(url.path)")
        #endif
        view.playWhenVisible?()
    }

    class Coordinator: NSObject {
        let onPlaybackEnded: () -> Void
        var asset: FoldzMascotAsset?
        var player: AVPlayer?

        init(onPlaybackEnded: @escaping () -> Void) {
            self.onPlaybackEnded = onPlaybackEnded
        }

        deinit {
            NotificationCenter.default.removeObserver(self)
        }

        @objc func playerDidFinish() {
            player?.pause()
            onPlaybackEnded()
        }
    }

    final class PlayerView: UIView {
        var playWhenVisible: (() -> Void)?

        override static var layerClass: AnyClass {
            AVPlayerLayer.self
        }

        var playerLayer: AVPlayerLayer {
            layer as! AVPlayerLayer
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            playWhenVisible?()
        }
    }
}

// MARK: - Reference Image Loader

private func loadReferenceImage(asset: FoldzMascotAsset) -> UIImage? {
    guard let url = Bundle.main.foldzMascotResourceURL(
        named: asset.referenceImageName,
        subdirectory: asset.referenceSubdirectory
    ) else {
        print("[FoldzMascotAnimation] ERROR: reference image not found at Resources/Mascot/References/\(asset.referenceImageName)")
        return nil
    }
    return UIImage(contentsOfFile: url.path)
}

private extension Bundle {
    func foldzMascotResourceURL(named resourceName: String, subdirectory: String) -> URL? {
        let resourceURL = URL(fileURLWithPath: resourceName)
        let baseName = resourceURL.deletingPathExtension().lastPathComponent
        let ext = resourceURL.pathExtension.isEmpty ? nil : resourceURL.pathExtension

        return url(forResource: baseName, withExtension: ext, subdirectory: subdirectory)
            ?? url(forResource: resourceName, withExtension: nil, subdirectory: subdirectory)
            ?? url(forResource: baseName, withExtension: ext)
            ?? url(forResource: resourceName, withExtension: nil)
    }
}

// MARK: - Main Component

struct FoldzMascotAnimation: View {
    /// Which animation to play
    let asset: FoldzMascotAsset

    /// Optional width override. Height is derived from the cropped illustration viewport.
    var width: CGFloat?
    var play: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The source files are 9:16 video frames with the illustration in the middle.
    /// Present them as a wide cropped viewport so the mascot reads at the intended size.
    private let viewportAspectRatio: CGFloat = 1.05

    var body: some View {
        Group {
            if reduceMotion || !play {
                referenceImageView
            } else {
                videoPlayerView
            }
        }
        .aspectRatio(viewportAspectRatio, contentMode: .fit)
        .frame(width: width)
        .background(BrandColors.cream)
        .clipped()
    }

    private var videoPlayerView: some View {
        FoldzMascotVideoPlayer(asset: asset) {
            // Keep the AVPlayerLayer mounted so it displays the paused final frame.
        }
    }

    @ViewBuilder
    private var referenceImageView: some View {
        if let uiImage = loadReferenceImage(asset: asset) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            // Fallback placeholder — shouldn't appear in production
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .overlay {
                    Text(asset.rawValue)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
        }
    }
}

// MARK: - Previews

#Preview("peek") {
    FoldzMascotAnimation(asset: .peek)
        .frame(height: 300)
        .background(Color(red: 248/255, green: 243/255, blue: 232/255))
}

#Preview("assign") {
    FoldzMascotAnimation(asset: .assign)
        .frame(height: 300)
        .background(Color(red: 248/255, green: 243/255, blue: 232/255))
}

#Preview("rhythm") {
    FoldzMascotAnimation(asset: .rhythm)
        .frame(height: 300)
        .background(Color(red: 248/255, green: 243/255, blue: 232/255))
}

#Preview("ready") {
    FoldzMascotAnimation(asset: .ready)
        .frame(height: 300)
        .background(Color(red: 248/255, green: 243/255, blue: 232/255))
}
