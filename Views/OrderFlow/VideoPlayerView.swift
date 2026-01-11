//
//  VideoPlayerView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import Combine
import SwiftUI
import AVKit
import Photos

struct VideoPlayerView: View {
    let streamUrl: String?
    @StateObject private var viewModel = VideoPlayerViewModel()
    @State private var showControls = true
    @State private var showSaveSuccess = false
    @State private var showSaveError = false
    @State private var controlsTimer: Timer?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Видео со стройки")
                    .font(.headline)

                Spacer()

                if viewModel.isLive {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 8, height: 8)
                        Text("LIVE")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                }
            }

            ZStack {
                if viewModel.isLoading {
                    loadingView
                } else if let player = viewModel.player {
                    videoPlayerView(player: player)
                } else if viewModel.hasError {
                    errorView
                } else {
                    placeholderView
                }
            }
            .alert("Скриншот сохранен", isPresented: $showSaveSuccess) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Фото сохранено в галерею")
            }
            .alert("Ошибка", isPresented: $showSaveError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Не удалось сохранить фото. Разрешите доступ к галерее в настройках.")
            }
        }
        .onAppear {
            if let streamUrl = streamUrl, !streamUrl.isEmpty {
                viewModel.loadStream(url: streamUrl)
            }
        }
        .onDisappear {
            viewModel.cleanup()
            controlsTimer?.invalidate()
        }
    }

    private var loadingView: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color.black, Color.black.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .aspectRatio(16/9, contentMode: .fit)
            .overlay(
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.2)
                        .tint(.white)
                    Text("Загрузка видео...")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
            )
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.2), radius: 10)
    }

    private func videoPlayerView(player: AVPlayer) -> some View {
        ZStack {
            CustomVideoPlayer(player: player)
                .aspectRatio(16/9, contentMode: .fit)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.2), radius: 10)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showControls.toggle()
                    }
                    resetControlsTimer()
                }

            if showControls {
                VStack {
                    Spacer()

                    HStack(spacing: 16) {
                        Button(action: {
                            if player.timeControlStatus == .playing {
                                player.pause()
                            } else {
                                player.play()
                            }
                            resetControlsTimer()
                        }) {
                            Image(systemName: player.timeControlStatus == .playing ? "pause.fill" : "play.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Color.black.opacity(0.6))
                                .clipShape(Circle())
                        }

                        Spacer()

                        Button(action: {
                            print("📸 Screenshot button tapped")
                            saveScreenshot(from: player)
                            resetControlsTimer()
                        }) {
                            VStack(spacing: 4) {
                                Image(systemName: "camera.fill")
                                    .font(.title3)
                                Text("Снимок")
                                    .font(.caption2)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(10)
                        }
                    }
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color.clear, Color.black.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .transition(.opacity)
            }
        }
    }

    private var errorView: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color.red.opacity(0.3), Color.red.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .aspectRatio(16/9, contentMode: .fit)
            .overlay(
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.red)

                    Text("Не удалось загрузить видео")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("Проверьте подключение к интернету")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Button(action: {
                        if let url = streamUrl {
                            viewModel.loadStream(url: url)
                        }
                    }) {
                        Label("Повторить", systemImage: "arrow.clockwise")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
            )
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.2), radius: 10)
    }

    private var placeholderView: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                VStack(spacing: 16) {
                    Image(systemName: "video.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)

                    Text("Видеопоток недоступен")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("Видео будет доступно во время активного строительства")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            )
            .aspectRatio(16/9, contentMode: .fit)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 5)
    }

    private func resetControlsTimer() {
        controlsTimer?.invalidate()
        controlsTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { _ in
            withAnimation(.easeInOut(duration: 0.3)) {
                showControls = false
            }
        }
    }

    private func saveScreenshot(from player: AVPlayer) {
        print("📸 Starting screenshot process...")

        guard let currentItem = player.currentItem else {
            print("❌ No current item")
            showSaveError = true
            return
        }

        let time = player.currentTime()
        let asset = currentItem.asset
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        imageGenerator.requestedTimeToleranceAfter = .zero
        imageGenerator.requestedTimeToleranceBefore = .zero

        Task {
            do {
                print("📸 Generating image...")
                let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                let image = UIImage(cgImage: cgImage)
                print("✅ Image generated")

                print("📸 Requesting photo library access...")
                let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
                print("📸 Authorization status: \(status.rawValue)")

                if status == .authorized || status == .limited {
                    print("📸 Saving to photo library...")
                    try await PHPhotoLibrary.shared().performChanges {
                        PHAssetChangeRequest.creationRequestForAsset(from: image)
                    }

                    print("✅ Screenshot saved successfully")
                    await MainActor.run {
                        showSaveSuccess = true
                    }
                } else {
                    print("❌ Photo library access denied")
                    await MainActor.run {
                        showSaveError = true
                    }
                }
            } catch {
                print("❌ Failed to save screenshot: \(error)")
                await MainActor.run {
                    showSaveError = true
                }
            }
        }
    }
}

struct CustomVideoPlayer: UIViewControllerRepresentable {
    let player: AVPlayer

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.showsPlaybackControls = false
        controller.videoGravity = .resizeAspect
        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
    }
}

@MainActor
class VideoPlayerViewModel: ObservableObject {
    @Published var player: AVPlayer?
    @Published var isLoading = false
    @Published var hasError = false
    @Published var isLive = false

    private var timeoutTask: Task<Void, Never>?

    func loadStream(url: String) {
        cleanup()

        isLoading = true
        hasError = false

        print("🎥 Loading video from: \(url)")

        guard let videoURL = URL(string: url) else {
            print("❌ Invalid URL")
            hasError = true
            isLoading = false
            return
        }

        let asset = AVAsset(url: videoURL)
        let playerItem = AVPlayerItem(asset: asset)

        player = AVPlayer(playerItem: playerItem)
        player?.automaticallyWaitsToMinimizeStalling = false

        timeoutTask = Task {
            try? await Task.sleep(nanoseconds: 10_000_000_000)
            if isLoading {
                print("⏱️ Video loading timeout")
                await MainActor.run {
                    hasError = true
                    isLoading = false
                }
            }
        }

        Task {
            for await status in playerItem.publisher(for: \.status).values {
                await MainActor.run {
                    switch status {
                    case .readyToPlay:
                        print("✅ Video ready to play")
                        isLoading = false
                        hasError = false
                        isLive = url.contains("live") || url.contains("stream")
                        player?.play()
                        timeoutTask?.cancel()
                    case .failed:
                        print("❌ Video failed to load: \(playerItem.error?.localizedDescription ?? "Unknown error")")
                        hasError = true
                        isLoading = false
                        timeoutTask?.cancel()
                    case .unknown:
                        print("⏳ Video status unknown")
                    @unknown default:
                        break
                    }
                }
            }
        }
    }

    func cleanup() {
        timeoutTask?.cancel()
        player?.pause()
        player = nil
        isLoading = false
        hasError = false
    }
}
