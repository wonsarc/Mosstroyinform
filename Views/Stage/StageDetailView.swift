//
//  StageDetailView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import Combine
import SwiftUI

struct StageDetailView: View {
    let stage: StagePreview
    @StateObject private var viewModel: StageDetailViewModel
    @State private var selectedDocument: DocumentFull?
    @State private var showingSignature = false

    init(stage: StagePreview) {
        self.stage = stage
        _viewModel = StateObject(wrappedValue: StageDetailViewModel(stageId: stage.id))
    }

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let stageFull = viewModel.stageFull {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            StatusBadgeView(status: stageFull.stageStatus)
                            Spacer()
                        }
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Описание")
                                .font(.headline)

                            Text(stageFull.description)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .padding(.horizontal)

                        if !stageFull.photos.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Фотографии")
                                    .font(.headline)
                                    .padding(.horizontal)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(stageFull.photos, id: \.self) { photoUrl in
                                            StagePhotoView(photoUrl: photoUrl)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }

                        if !stageFull.documents.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Документы")
                                        .font(.headline)

                                    Spacer()

                                    if stageFull.allDocumentsSigned {
                                        HStack(spacing: 4) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                            Text("Все подписаны")
                                                .font(.caption)
                                                .foregroundColor(.green)
                                        }
                                    } else {
                                        Text("\(stageFull.pendingDocuments.count) требуют подписи")
                                            .font(.caption)
                                            .foregroundColor(.orange)
                                    }
                                }
                                .padding(.horizontal)

                                VStack(spacing: 12) {
                                    ForEach(stageFull.documents) { document in
                                        DocumentRowView(
                                            document: document,
                                            onSign: {
                                                selectedDocument = document
                                                showingSignature = true
                                            }
                                        )
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        if stageFull.allDocumentsSigned && !stageFull.isCompleted {
                            VStack(spacing: 12) {
                                Text("Все документы подписаны. Этап готов к завершению.")
                                    .font(.subheadline)
                                    .foregroundColor(.green)
                                    .multilineTextAlignment(.center)

                                Button(action: {
                                    #warning("завершить этап?")
                                }) {
                                    Label("Этап завершен", systemImage: "checkmark.circle.fill")
                                        .fontWeight(.semibold)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.green)
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }
                            }
                            .padding()
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
                .refreshable {
                    await viewModel.refreshStage()
                }
            } else if let errorMessage = viewModel.errorMessage {
                ErrorStateView(
                    message: errorMessage,
                    retryAction: {
                        Task {
                            await viewModel.loadStageDetail()
                        }
                    }
                )
            }
        }
        .onChange(of: viewModel.stageFull?.allDocumentsSigned) { allSigned in
            if allSigned == true {
            }
        }
        .navigationTitle(stage.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedDocument) { document in
            DocumentSigningView(
                document: document,
                onSign: { comment, signature in
                    await viewModel.signDocument(document, comment: comment, signature: signature)
                }
            )
        }
        .task {
            await viewModel.loadStageDetail()
        }
    }
}

@MainActor
class StageDetailViewModel: ObservableObject {
    @Published var stageFull: StageFull?
    @Published var isLoading = false
    @Published var errorMessage: String?

    let stageId: Int64

    init(stageId: Int64) {
        self.stageId = stageId
    }

    func loadStageDetail() async {
        isLoading = true
        errorMessage = nil

        do {
            stageFull = try await APIService.shared.fetchStageDetail(id: stageId)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func refreshStage() async {
        await loadStageDetail()
    }

    func signDocument(_ document: DocumentFull, comment: String?, signature: UIImage?) async {
        do {
            print("📝 Подписание документа: \(document.name)")
            if let comment = comment {
                print("💬 Комментарий: \(comment)")
            }
            print("✍️ Подпись: \(signature != nil ? "Есть" : "Нет")")

            let signedDoc = try await APIService.shared.signDocument(id: document.id)

            if var updatedStage = stageFull,
               let index = updatedStage.documents.firstIndex(where: { $0.id == document.id }) {
                updatedStage.documents[index] = signedDoc
                stageFull = updatedStage
            }

            await refreshStage()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
