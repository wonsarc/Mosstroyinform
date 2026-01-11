//
//  ProjectsListView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 09.12.2025.
//

import SwiftUI
import Combine

@MainActor
class ProjectsViewModel: ObservableObject {
    @Published var projects: [ProjectPreview] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showSuccessAlert = false
    @Published var successMessage = ""
    
    func loadProjects() async {
        isLoading = true
        errorMessage = nil
        
        do {
            projects = try await APIService.shared.fetchProjects()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func createDemoProjects() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let projects = try await APIService.shared.createDemoProjects()
            successMessage = "Создано проектов: \(projects.count)"
            showSuccessAlert = true
            
            await loadProjects()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}

struct ProjectsListView: View {
    @StateObject private var viewModel = ProjectsViewModel()
    @EnvironmentObject var appState: AppState
    @State private var searchText = ""
    
    var filteredProjects: [ProjectPreview] {
        if searchText.isEmpty {
            return viewModel.projects
        }
        return viewModel.projects.filter {
            $0.title.localizedCaseInsensitiveContains(searchText)
        }
    }
    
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
                            await viewModel.loadProjects()
                        }
                    }
                )
            } else if viewModel.projects.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "house.circle")
                        .font(.system(size: 80))
                        .foregroundColor(.gray)
                    
                    Text("Нет проектов")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Создайте демо-проекты для тестирования")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button(action: {
                        Task {
                            await viewModel.createDemoProjects()
                        }
                    }) {
                        Label("Создать тестовые проекты", systemImage: "plus.circle.fill")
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
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(filteredProjects) { project in
                            NavigationLink(value: FlowDestination.projectDetail(project)) {
                                ProjectCardView(project: project)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .refreshable {
                        await viewModel.loadProjects()
                    }
                    .overlay(alignment: .top) {
                        if viewModel.isLoading {
                            HStack(spacing: 8) {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("Обновление...")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(8)
                            .background(.ultraThinMaterial)
                            .cornerRadius(20)
                            .padding(.top, 8)
                        }
                    }
                    .padding()
                }
                .refreshable {
                    await viewModel.loadProjects()
                }
            }
        }
        .navigationTitle("Каталог проектов")
        .searchable(text: $searchText, prompt: "Поиск проектов")
        .alert("Успех", isPresented: $viewModel.showSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.successMessage)
        }
        .task {
            await viewModel.loadProjects()
        }
    }
}
