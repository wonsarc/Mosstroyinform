//
//  StageRowView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI

struct StageRowView: View {
    let stage: StagePreview
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 28, height: 28)
                        .shadow(color: statusColor.opacity(0.4), radius: 4, x: 0, y: 2)

                    Image(systemName: statusIcon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }

                if !isLast {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: stage.isCompleted
                                ? [Color.green.opacity(0.3), Color.green.opacity(0.1)]
                                : [Color.gray.opacity(0.2), Color.gray.opacity(0.1)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 3)
                        .frame(minHeight: 50)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(stage.title)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Spacer()

                    StatusBadgeView(status: stage.stageStatus)
                }

                Text(statusText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
            )
            .padding(.bottom, isLast ? 0 : 12)
        }
        .padding(.horizontal)
        .contentShape(Rectangle())
    }

    private var statusColor: Color {
        switch stage.stageStatus {
        case "COMPLETED": return .green
        case "IN_PROGRESS": return .blue
        default: return .gray.opacity(0.5)
        }
    }

    private var statusIcon: String {
        switch stage.stageStatus {
        case "COMPLETED": return "checkmark"
        case "IN_PROGRESS": return "hammer.fill"
        default: return "clock"
        }
    }

    private var statusText: String {
        switch stage.stageStatus {
        case "COMPLETED": return "Этап завершен"
        case "IN_PROGRESS": return "В работе"
        case "NOT_STARTED": return "Ожидает начала"
        default: return stage.stageStatus
        }
    }
}
