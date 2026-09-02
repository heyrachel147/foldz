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
import AVKit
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

struct FoldzMascotVideoPlayer: UIViewControllerRepresentable {
    let asset: FoldzMascotAsset
    let onPlaybackEnded: () -> Void

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let vc = AVPlayerViewController()
        vc.showsPlaybackControls = false
        vc.videoGravity = .resizeAspect
        vc.view.backgroundColor = .clear

        guard let url = Bundle.main.foldzMascotResourceURL(
            named: asset.videoName,
            subdirectory: asset.videoSubdirectory
        ) else {
            print("[FoldzMascotAnimation] ERROR: video not found at Resources/Mascot/Video/\(asset.videoName)")
            return vc
        }

        let player = AVPlayer(url: url)
        vc.player = player

        context.coordinator.player = player
        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.playerDidFinish),
            name: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem
        )

        player.play()
        return vc
    }

    func updateUIViewController(_ controller: AVPlayerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onPlaybackEnded: onPlaybackEnded)
    }

    class Coordinator: NSObject {
        let onPlaybackEnded: () -> Void
        weak var player: AVPlayer?

        init(onPlaybackEnded: @escaping () -> Void) {
            self.onPlaybackEnded = onPlaybackEnded
        }

        @objc func playerDidFinish() {
            player?.pause()
            onPlaybackEnded()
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
        url(forResource: resourceName, withExtension: nil, subdirectory: subdirectory)
            ?? url(forResource: resourceName, withExtension: nil)
    }
}

// MARK: - Main Component

struct FoldzMascotAnimation: View {
    /// Which animation to play
    let asset: FoldzMascotAsset

    /// Optional width override. Height is derived from 9:16 aspect ratio.
    var width: CGFloat?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasFinishedPlaying = false

    /// Aspect ratio of the mascot illustration (9:16)
    private let aspectRatio: CGFloat = 9.0 / 16.0

    var body: some View {
        Group {
            if reduceMotion || hasFinishedPlaying {
                referenceImageView
            } else {
                videoPlayerView
            }
        }
        .aspectRatio(aspectRatio, contentMode: .fit)
        .frame(width: width)
        .clipped()
    }

    private var videoPlayerView: some View {
        FoldzMascotVideoPlayer(asset: asset) {
            withAnimation(.easeInOut(duration: 0.1)) {
                hasFinishedPlaying = true
            }
        }
    }

    @ViewBuilder
    private var referenceImageView: some View {
        if let uiImage = loadReferenceImage(asset: asset) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(aspectRatio, contentMode: .fit)
        } else {
            // Fallback placeholder — shouldn't appear in production
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .aspectRatio(aspectRatio, contentMode: .fit)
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
