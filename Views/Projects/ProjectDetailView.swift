//
//  ProjectDetailView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 09.12.2025.
//

import SwiftUI
import Combine

@MainActor
class ProjectDetailViewModel: ObservableObject {
    @Published var projectFull: ProjectFull?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    let projectId: Int64
    
    init(projectId: Int64) {
        self.projectId = projectId
    }
    
    func loadProjectDetail() async {
        isLoading = true
        errorMessage = nil
        
        do {
            projectFull = try await APIService.shared.fetchProjectDetail(id: projectId)
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}

struct ProjectDetailView: View {
    let project: ProjectPreview
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var mainViewModel: MainFlowViewModel
    @StateObject private var viewModel: ProjectDetailViewModel
    @State private var showingOrderConfirmation = false
    @State private var isSubmittingOrder = false
    @State private var selectedImageIndex = 0
    @Environment(\.dismiss) private var dismiss
    
    init(project: ProjectPreview) {
        self.project = project
        _viewModel = StateObject(wrappedValue: ProjectDetailViewModel(projectId: project.id))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 100)
                } else if let projectFull = viewModel.projectFull {
                    imageGallery(images: projectFull.images)
                    
                    VStack(alignment: .leading, spacing: 24) {
                        headerSection(projectFull: projectFull)
                        
                        Divider()
                        
                        statsSection(projectFull: projectFull)
                        
                        Divider()
                        
                        descriptionSection(projectFull: projectFull)
                        
                        Divider()
                        
                        technicalSection(projectFull: projectFull)
                    }
                    .padding()
                } else if let errorMessage = viewModel.errorMessage {
                    ErrorStateView(
                        message: errorMessage,
                        retryAction: {
                            Task {
                                await viewModel.loadProjectDetail()
                            }
                        }
                    )
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(project.title)
                    .font(.headline)
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .task {
            await viewModel.loadProjectDetail()
        }
        .alert("Подтверждение заказа", isPresented: $showingOrderConfirmation) {
            Button("Отмена", role: .cancel) { }
            Button("Подтвердить") {
                Task {
                    await submitOrder()
                }
            }
        } message: {
            Text("Вы хотите заказать строительство проекта «\(project.title)»?")
        }
    }
    
    private func imageGallery(images: [String]) -> some View {
        TabView(selection: $selectedImageIndex) {
            ForEach(Array(images.enumerated()), id: \.offset) { index, imageUrl in
                AsyncImage(url: URL(string: imageUrl)) { phase in
                    switch phase {
                    case .empty:
                        imagePlaceholder
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        imagePlaceholder
                    @unknown default:
                        imagePlaceholder
                    }
                }
                .frame(height: 350)
                .clipped()
                .tag(index)
            }
        }
        .frame(height: 350)
        .tabViewStyle(.page(indexDisplayMode: .always))
        .overlay(alignment: .bottomTrailing) {
            HStack(spacing: 4) {
                Image(systemName: "photo.stack")
                    .font(.caption)
                Text("\(selectedImageIndex + 1)/\(images.count)")
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.ultraThinMaterial)
            .cornerRadius(20)
            .padding()
        }
    }
    
    private func headerSection(projectFull: ProjectFull) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(projectFull.title)
                .font(.system(size: 28, weight: .bold))
            
            HStack(spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.caption)
                    Text("4.8")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                .foregroundColor(.orange)
                
                Text("·")
                    .foregroundColor(.secondary)
                
                Text("127 отзывов")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("От")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(projectFull.formattedPrice)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Срок строительства")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue.opacity(0.1))
            )
        }
    }
    
    private func statsSection(projectFull: ProjectFull) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Характеристики")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(icon: "square.grid.3x3", title: "Площадь", value: "\(projectFull.square) м²", color: .blue)
                StatCard(icon: "bed.double", title: "Комнат", value: "\(projectFull.roomsCount)", color: .green)
                StatCard(icon: "building.2", title: "Этажей", value: "\(projectFull.floorsCount)", color: .orange)
                StatCard(icon: "ruler", title: "Высота", value: "\(projectFull.floorsCount * 3) м", color: .purple)
            }
        }
    }
    
    private func descriptionSection(projectFull: ProjectFull) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Описание")
                .font(.headline)
            
            Text(projectFull.description)
                .font(.body)
                .foregroundColor(.secondary)
                .lineSpacing(4)
        }
    }
    
    private func technicalSection(projectFull: ProjectFull) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Технические характеристики")
                .font(.headline)
            
            VStack(spacing: 12) {
                TechRow(icon: "building.columns", title: "Материал стен", value: projectFull.wallMaterials)
                TechRow(icon: "square.stack.3d.down.right", title: "Фундамент", value: projectFull.foundation)
                TechRow(icon: "house.lodge", title: "Материал кровли", value: projectFull.roofMaterials)
            }
        }
    }
    
    private var bottomBar: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [Color(.systemBackground).opacity(0), Color(.systemBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 20)
            
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Стоимость")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(project.formattedPrice)
                        .font(.title3)
                        .fontWeight(.bold)
                        .minimumScaleFactor(0.8)
                        .lineLimit(1)
                }
                .layoutPriority(1)
                
                Spacer(minLength: 8)
                
                Button(action: {
                    showingOrderConfirmation = true
                }) {
                    HStack(spacing: 6) {
                        if isSubmittingOrder {
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(0.8)
                        } else {
                            Text("Заказать")
                                .fontWeight(.semibold)
                                .minimumScaleFactor(0.8)
                                .lineLimit(1)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 14))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .shadow(color: .blue.opacity(0.4), radius: 6, x: 0, y: 3)
                }
                .disabled(isSubmittingOrder)
                .layoutPriority(2)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: -5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .background(
            Color.clear
        )
    }
    
    private var imagePlaceholder: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Image(systemName: "house.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue.opacity(0.3))
            )
    }
    
    private func submitOrder() async {
        isSubmittingOrder = true
        
        if let order = await mainViewModel.createOrder(projectId: project.id) {
            await MainActor.run {
                appState.navigationPath = NavigationPath()
                appState.navigateToOrderFlow(order)
                isSubmittingOrder = false
            }
        } else {
            isSubmittingOrder = false
        }
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

struct TechRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 32, height: 32)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct CharacteristicRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Label(title, systemImage: icon)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

struct TechSpecRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}
