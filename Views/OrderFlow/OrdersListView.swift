//
//  OrdersListView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI
import Combine

struct OrdersListView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = OrdersListViewModel()

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = viewModel.errorMessage {
                ErrorStateView(
                    message: errorMessage,
                    retryAction: {
                        Task {
                            await viewModel.loadOrders()
                        }
                    }
                )
            } else if viewModel.orders.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 80))
                        .foregroundColor(.gray)

                    Text("Нет заказов")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("Выберите проект для начала строительства")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    Button(action: {
                        if !appState.navigationPath.isEmpty {
                            appState.navigationPath.removeLast()
                        }
                    }) {
                        Label("Перейти к проектам", systemImage: "house.fill")
                            .fontWeight(.semibold)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                List {
                    ForEach(viewModel.orders) { order in
                        Button(action: {
                            Task {
                                await viewModel.selectOrder(order)
                            }
                        }) {
                            OrderRowView(order: order)
                        }
                    }
                }
                .listStyle(.plain)
                .refreshable {
                    await viewModel.loadOrders()
                }
            }
        }
        .navigationTitle("Мои заказы")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    appState.navigationPath = NavigationPath()
                }) {
                    Label("Проекты", systemImage: "house")
                }
            }
        }
        .task {
            await viewModel.loadOrders()
        }
        .onChange(of: viewModel.selectedOrderFull) { orderFull in
            if let orderFull = orderFull {
                appState.navigateToOrderFlow(orderFull)
            }
        }
    }
}

@MainActor
class OrdersListViewModel: ObservableObject {
    @Published var orders: [OrderPreview] = []
    @Published var selectedOrderFull: OrderFull?
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadOrders() async {
        isLoading = true
        errorMessage = nil

        do {
            orders = try await APIService.shared.fetchOrders()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func selectOrder(_ order: OrderPreview) async {
        do {
            selectedOrderFull = try await APIService.shared.fetchOrderDetail(id: order.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct OrderRowView: View {
    let order: OrderPreview

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: statusIcon)
                .font(.title2)
                .foregroundColor(statusColor)
                .frame(width: 40, height: 40)
                .background(statusColor.opacity(0.1))
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 4) {
                Text(order.title)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(statusText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }

    private var statusIcon: String {
        switch order.status {
        case "COMPLETED": return "checkmark.circle.fill"
        case "IN_PROGRESS": return "hammer.circle.fill"
        default: return "clock.circle.fill"
        }
    }

    private var statusColor: Color {
        switch order.status {
        case "COMPLETED": return .green
        case "IN_PROGRESS": return .blue
        default: return .orange
        }
    }

    private var statusText: String {
        switch order.status {
        case "COMPLETED": return "Завершено"
        case "IN_PROGRESS": return "В процессе"
        case "NOT_STARTED": return "Ожидание"
        default: return order.status
        }
    }
}
