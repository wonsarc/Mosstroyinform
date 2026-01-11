//
//  MainFlowView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI
import Combine

@MainActor
class MainFlowViewModel: ObservableObject {
    @Published var orders: [OrderPreview] = []
    @Published var activeOrder: OrderFull?
    @Published var isLoading = false
    @Published var errorMessage: String?

    var hasActiveOrder: Bool {
        activeOrder != nil
    }

    func loadOrders() async {
        isLoading = true

        do {
            orders = try await APIService.shared.fetchOrders()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func createOrder(projectId: Int64) async -> OrderFull? {
        do {
            let order = try await APIService.shared.createOrder(projectId: projectId)
            activeOrder = order
            await loadOrders()
            return order
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }
}

struct MainFlowView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authManager: AuthManager
    @StateObject private var viewModel = MainFlowViewModel()

    var body: some View {
        NavigationStack(path: $appState.navigationPath) {
            ProjectsListView()
                .navigationDestination(for: FlowDestination.self) { destination in
                    switch destination {
                    case .projectDetail(let project):
                        ProjectDetailView(project: project)
                            .environmentObject(viewModel)

                    case .orderFlow(let order):
                        OrderFlowView(order: order)
                            .environmentObject(appState)

                    case .stageDetail(let stage):
                        StageDetailView(stage: stage)
                            .environmentObject(appState)

                    case .ordersList:
                        OrdersListView()
                            .environmentObject(appState)

                    case .chat(let orderId):
                        ChatView(orderId: orderId)
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Menu {
                            if !viewModel.orders.isEmpty {
                                Button(action: {
                                    appState.navigateToOrdersList()
                                }) {
                                    Label("Мои заказы (\(viewModel.orders.count))", systemImage: "list.bullet")
                                }

                                Divider()
                            }

                            Button(action: {
                                Task {
                                    await viewModel.loadOrders()
                                }
                            }) {
                                Label("Обновить", systemImage: "arrow.clockwise")
                            }

                            Divider()

                            Button(role: .destructive, action: {
                                authManager.logout()
                            }) {
                                Label("Выйти", systemImage: "rectangle.portrait.and.arrow.right")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
        }
        .environmentObject(viewModel)
        .task {
            await viewModel.loadOrders()
        }
    }
}
