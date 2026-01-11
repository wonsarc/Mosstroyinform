//
//  SignatureSheetView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI

struct SignatureSheetView: View {
    let document: DocumentFull
    let onSign: (UIImage?) async -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var signature: UIImage?
    @State private var isSigning = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)

                    Text(document.name)
                        .font(.title3)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                }
                .padding()

                VStack {
                    Rectangle()
                        .fill(Color.white)
                        .overlay(
                            VStack(spacing: 16) {
                                Image(systemName: "doc.text.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.gray)
                                Text("Документ PDF")
                                    .font(.headline)
                                Text(document.name)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                                .padding()
                        )
                        .frame(height: 250)
                        .cornerRadius(12)
                        .shadow(radius: 2)

                    if !document.url.isEmpty {
                        Button(action: {
                            if let url = URL(string: document.url) {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            Label("Открыть документ", systemImage: "arrow.up.right.square")
                                .font(.subheadline)
                        }
                    }
                }
                .padding(.horizontal)

                Divider()

                VStack(spacing: 12) {
                    Text("Поставьте вашу подпись")
                        .font(.headline)

                    SignatureCanvasView(signature: $signature)
                        .frame(height: 200)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )

                    Button("Очистить") {
                        signature = nil
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
                .padding(.horizontal)

                Spacer()

                VStack(spacing: 12) {
                    Button(action: {
                        Task {
                            await signDocument()
                        }
                    }) {
                        if isSigning {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Подписать документ")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(signature != nil ? Color.green : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .disabled(signature == nil || isSigning)

                    Button("Отмена") {
                        dismiss()
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .foregroundColor(.primary)
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Подписание")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func signDocument() async {
        isSigning = true
        await onSign(signature)
        isSigning = false
        dismiss()
    }
}
