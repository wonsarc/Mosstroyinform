//
//  DocumentRowView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI

struct DocumentRowView: View {
    let document: DocumentFull
    let onSign: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: document.signed ? "checkmark.circle.fill" : "doc.text.fill")
                .font(.title2)
                .foregroundColor(document.signed ? .green : .blue)
                .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(document.name)
                    .font(.headline)

                if document.signed {
                    Text("Подписан")
                        .font(.caption)
                        .foregroundColor(.green)
                } else {
                    Text("Требует подписи")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }

            Spacer()

            if !document.signed {
                Button(action: onSign) {
                    Text("Подписать")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            } else {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}
