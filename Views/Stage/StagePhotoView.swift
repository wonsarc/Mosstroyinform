//
//  StagePhotoView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI

struct StagePhotoView: View {
    let photoUrl: String
    @State private var showingFullScreen = false

    var body: some View {
        Button(action: {
            showingFullScreen = true
        }) {
            AsyncImage(url: URL(string: photoUrl)) { phase in
                switch phase {
                case .empty:
                    photoPlaceholder
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 200, height: 150)
                        .clipped()
                        .cornerRadius(12)
                case .failure:
                    photoPlaceholder
                @unknown default:
                    photoPlaceholder
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingFullScreen) {
            NavigationStack {
                AsyncImage(url: URL(string: photoUrl)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    default:
                        photoPlaceholder
                    }
                }
                .navigationTitle("Фото")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Готово") {
                            showingFullScreen = false
                        }
                    }
                }
            }
        }
    }

    private var photoPlaceholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .frame(width: 200, height: 150)
            .overlay(
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundColor(.white)
            )
            .cornerRadius(12)
    }
}
