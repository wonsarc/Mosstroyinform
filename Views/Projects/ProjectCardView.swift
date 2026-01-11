//
//  ProjectCardView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 09.12.2025.
//

import SwiftUI

struct ProjectCardView: View {
    let project: ProjectPreview
    @State private var isPressed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: URL(string: project.mainImage)) { phase in
                    switch phase {
                    case .empty:
                        projectPlaceholder
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(16/9, contentMode: .fill)
                    case .failure:
                        projectPlaceholder
                    @unknown default:
                        projectPlaceholder
                    }
                }
                .frame(height: 200)
                .clipped()

                LinearGradient(
                    colors: [.clear, .black.opacity(0.7)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                HStack(spacing: 4) {
                    Image(systemName: "square.grid.3x3.fill")
                        .font(.caption2)
                    Text("\(project.square) м²")
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial)
                .cornerRadius(8)
                .padding(12)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text(project.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)

                HStack(spacing: 20) {
                    HStack(spacing: 4) {
                        Image(systemName: "building.2.fill")
                            .font(.caption)
                        Text("\(project.floorsCount) эт.")
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }

                Divider()

                HStack {
                    Text(project.formattedPrice)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)

                    Spacer()

                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title3)
                        .foregroundColor(.blue)
                }
            }
            .padding(16)
        }
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(
            color: Color.black.opacity(isPressed ? 0.3 : 0.1),
            radius: isPressed ? 12 : 8,
            x: 0,
            y: isPressed ? 6 : 4
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
    }

    private var projectPlaceholder: some View {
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
                    .font(.system(size: 60))
                    .foregroundColor(.blue.opacity(0.3))
            )
    }
}
