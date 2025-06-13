@preconcurrency import AVKit
import SwiftUI

struct WelcomeScreen: View {
    let navigateToNext: () -> Void
    let url = Bundle.main.url(forResource: "KTO", withExtension: "mp4")
    var body: some View {
        VideoPlayerView(onFinished: navigateToNext, url: url!)
    }
}

enum VideoPlayError: Error {
    case assetLoadingFailed
    case itemStatusFailed
    case itemStatusUnknown
}

struct VideoPlayerView: View {
    let onFinished: () -> Void
    let url: URL
    @StateObject private var playerViewModel = VideoPlayerViewModel()
    
    var body: some View {
        VideoPlayer(player: playerViewModel.player)
            .task {
                do {
                    try await playerViewModel.play(with: url)
                    onFinished()
                } catch {
                    print("Video playback error: \(error)")
                }
            }
    }
}

@MainActor
class VideoPlayerViewModel: ObservableObject {
    @Published var player: AVPlayer?
    private var observer: NSKeyValueObservation?
    
    deinit {
        observer?.invalidate()
        observer = nil
    }
    
    func play(with url: URL) async throws {
        let asset = try await loadPlayerAsset(with: url)
        let item = AVPlayerItem(asset: asset)
        player = AVPlayer(playerItem: item)
        
        let statusStream = AsyncStream { continuation in
            observer = item.observe(\.status, options: [.old, .new]) { item, _ in
                continuation.yield(item.status)
            }
        }
        
        for await status in statusStream {
            switch status {
            case .readyToPlay:
                await waitForPlaybackCompletion(item)
                return
            case .unknown:
                continue
            case .failed:
                throw VideoPlayError.itemStatusFailed
            @unknown default:
                throw VideoPlayError.itemStatusUnknown
            }
        }
    }
    
    private func loadPlayerAsset(with url: URL) async throws -> AVAsset {
        let asset = AVAsset(url: url)
        
        do {
            let isPlayable = try await asset.load(.isPlayable)
            if isPlayable {
                return asset
            } else {
                throw VideoPlayError.assetLoadingFailed
            }
        } catch {
            throw VideoPlayError.assetLoadingFailed
        }
    }
    
    private func waitForPlaybackCompletion(_ item: AVPlayerItem) async {
        await withCheckedContinuation { continuation in
            NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: item,
                queue: nil
            ) { _ in
                continuation.resume()
            }
            
            player?.play()
        }
    }
}
