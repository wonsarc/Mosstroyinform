//
//  StatusBadgeView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI

struct StatusBadgeView: View {
    let status: String

    var body: some View {
        Text(statusText)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(backgroundColor)
            .foregroundColor(.white)
            .cornerRadius(8)
    }

    private var statusText: String {
        switch status {
        case "COMPLETED": return "Завершено"
        case "IN_PROGRESS": return "В процессе"
        case "NOT_STARTED": return "Ожидает"
        default: return status
        }
    }

    private var backgroundColor: Color {
        switch status {
        case "COMPLETED": return .green
        case "IN_PROGRESS": return .blue
        case "NOT_STARTED": return .orange
        default: return .gray
        }
    }
}
