//
//  OrderFlowView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI
import Combine

struct OrderFlowView: View {
    @StateObject private var viewModel: OrderFlowViewModel
    @EnvironmentObject var appState: AppState
    @State private var showingCompletion = false
    @State private var animateProgress = false

    init(order: OrderFull) {
        _viewModel = StateObject(wrappedValue: OrderFlowViewModel(order: order))
    }

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let order = viewModel.order {
                ScrollView {
                    VStack(spacing: 24) {
                        headerView(order: order)

                        progressView(order: order)

                        stagesView(order: order)

                        if let streamUrl = order.streamUrl {
                            VideoPlayerView(streamUrl: streamUrl)
                                .padding(.horizontal)
                        }

                        ChatPlaceholderView(orderId: order.id)
                            .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
                .refreshable {
                    await viewModel.refreshOrder()
                }
            } else if let errorMessage = viewModel.errorMessage {
                ErrorStateView(
                    message: errorMessage,
                    retryAction: {
                        Task {
                            await viewModel.refreshOrder()
                        }
                    }
                )
            }
        }
        .navigationTitle("Строительство")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showingCompletion) {
            CompletionView()
        }
        .task {
            await viewModel.refreshOrder()
            withAnimation(.easeInOut(duration: 1.0)) {
                animateProgress = true
            }
        }
    }

    // MARK: - Subviews

    private func headerView(order: OrderFull) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.6), Color.blue.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 200)
                .overlay(
                    VStack(spacing: 8) {
                        Image(systemName: "building.2.crop.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white)

                        Text(order.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                )
                .overlay(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.3)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }

    private func progressView(order: OrderFull) -> some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Общий прогресс")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(statusText(order.status))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                        .frame(width: 70, height: 70)

                    Circle()
                        .trim(from: 0, to: animateProgress ? order.progress : 0)
                        .stroke(
                            LinearGradient(
                                colors: [Color.blue, Color.blue.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 70, height: 70)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 1.0, dampingFraction: 0.8), value: animateProgress)

                    Text("\(Int(order.progress * 100))%")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color.blue, Color.blue.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: animateProgress ? geometry.size.width * order.progress : 0, height: 8)
                        .cornerRadius(4)
                        .animation(.spring(response: 1.0, dampingFraction: 0.8), value: animateProgress)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal)
    }

    private func stagesView(order: OrderFull) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Этапы строительства")
                    .font(.headline)

                Spacer()

                Text("\(order.stages.filter { $0.isCompleted }.count)/\(order.stages.count)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)

            ForEach(Array(order.stages.enumerated()), id: \.element.id) { index, stage in
                NavigationLink(value: FlowDestination.stageDetail(stage)) {
                    StageRowView(
                        stage: stage,
                        isLast: index == order.stages.count - 1
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    private func statusText(_ status: String) -> String {
        switch status {
        case "NOT_STARTED": return "Ожидание начала"
        case "IN_PROGRESS": return "Строительство идет"
        case "COMPLETED": return "Завершено"
        default: return status
        }
    }
}

@MainActor
class OrderFlowViewModel: ObservableObject {
    @Published var order: OrderFull?
    @Published var isLoading = false
    @Published var errorMessage: String?

    let orderId: Int64

    init(order: OrderFull) {
        self.order = order
        self.orderId = order.id
    }

    func refreshOrder() async {
        isLoading = true
        errorMessage = nil

        do {
            order = try await APIService.shared.fetchOrderDetail(id: orderId)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
