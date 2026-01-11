//
//  MosstroyinformApp.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 09.12.2025.
//

import SwiftUI
import Combine

@main
struct MosstroyinformApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var authManager = AuthManager.shared

    var body: some Scene {
        WindowGroup {
            if authManager.isAuthenticated {
                MainFlowView()
                    .environmentObject(appState)
                    .environmentObject(authManager)
            } else {
                AuthView()
                    .environmentObject(authManager)
            }
        }
    }
}

@MainActor
class AppState: ObservableObject {
    @Published var navigationPath = NavigationPath()
    @Published var currentOrder: OrderFull?

    func navigateToProjectDetail(_ project: ProjectPreview) {
        navigationPath.append(FlowDestination.projectDetail(project))
    }

    func navigateToOrderFlow(_ order: OrderFull) {
        currentOrder = order
        navigationPath.append(FlowDestination.orderFlow(order))
    }

    func navigateToStage(_ stage: StagePreview) {
        navigationPath.append(FlowDestination.stageDetail(stage))
    }

    func navigateToOrdersList() {
        navigationPath.append(FlowDestination.ordersList)
    }

    func navigateToChat(orderId: Int64) {
        navigationPath.append(FlowDestination.chat(orderId))
    }

    func resetFlow() {
        navigationPath = NavigationPath()
        currentOrder = nil
    }
}

enum FlowDestination: Hashable {
    case projectDetail(ProjectPreview)
    case orderFlow(OrderFull)
    case stageDetail(StagePreview)
    case ordersList
    case chat(Int64)
}
