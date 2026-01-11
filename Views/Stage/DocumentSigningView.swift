//
//  DocumentSigningView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI
import PDFKit

struct DocumentSigningView: View {
    let document: DocumentFull
    let onSign: (String?, UIImage?) async -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var signature: UIImage?
    @State private var comment: String = ""
    @State private var isSigning = false
    @State private var showPDF = false
    @State private var currentStep = SigningStep.review

    enum SigningStep {
        case review
        case comment
        case signature
        case confirm
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach([SigningStep.review, .comment, .signature, .confirm], id: \.self) { step in
                            Rectangle()
                                .fill(stepColor(step))
                                .frame(height: 4)

                            if step != .confirm {
                                Rectangle()
                                    .fill(currentStep >= step ? Color.blue : Color.gray.opacity(0.3))
                                    .frame(width: 20, height: 4)
                            }
                        }
                    }
                    .animation(.easeInOut(duration: 0.3), value: currentStep)

                    HStack {
                        ForEach([SigningStep.review, .comment, .signature, .confirm], id: \.self) { step in
                            VStack(spacing: 4) {
                                ZStack {
                                    Circle()
                                        .fill(stepColor(step))
                                        .frame(width: 24, height: 24)
                                        .shadow(color: stepColor(step).opacity(0.3), radius: 4)

                                    if step < currentStep {
                                        Image(systemName: "checkmark")
                                            .font(.caption)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                    } else if step == currentStep {
                                        Circle()
                                            .fill(.white)
                                            .frame(width: 8, height: 8)
                                    }
                                }

                                Text(stepTitle(step))
                                    .font(.caption2)
                                    .foregroundColor(step <= currentStep ? .primary : .secondary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding()
                }
                .background(Color(.systemGray6))

                ScrollView {
                    VStack(spacing: 24) {
                        switch currentStep {
                        case .review:
                            reviewStep
                        case .comment:
                            commentStep
                        case .signature:
                            signatureStep
                        case .confirm:
                            confirmStep
                        }
                    }
                    .padding()
                }

                Divider()

                HStack(spacing: 12) {
                    if currentStep != .review {
                        Button("Назад") {
                            previousStep()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray5))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                    }

                    Button(action: {
                        if currentStep == .confirm {
                            Task {
                                await signDocument()
                            }
                        } else {
                            nextStep()
                        }
                    }) {
                        if isSigning {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text(buttonTitle)
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canProceed ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .disabled(!canProceed || isSigning)
                }
                .padding()
                .background(Color(.systemBackground))
            }
            .navigationTitle("Подписание документа")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showPDF) {
                PDFViewerSheet(url: document.url)
            }
        }
    }

    private var reviewStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)

            Text(document.name)
                .font(.title3)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Text("Пожалуйста, внимательно ознакомьтесь с документом перед подписанием")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            VStack {
                Rectangle()
                    .fill(Color.white)
                    .frame(height: 300)
                    .overlay(
                        VStack(spacing: 16) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("Предварительный просмотр")
                                .font(.headline)
                                .foregroundColor(.gray)
                        }
                    )
                    .cornerRadius(12)
                    .shadow(radius: 2)

                if !document.url.isEmpty {
                    Button(action: {
                        showPDF = true
                    }) {
                        Label("Открыть полный документ", systemImage: "arrow.up.right.square")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(10)
                    }
                }
            }
        }
    }

    private var commentStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Комментарий")
                    .font(.headline)

                Text("Добавьте комментарий или замечания к документу (опционально)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Ваш комментарий:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                TextEditor(text: $comment)
                    .frame(height: 150)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )

                Text("\(comment.count)/500")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Быстрые комментарии:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(quickComments, id: \.self) { quickComment in
                        Button(action: {
                            if comment.isEmpty {
                                comment = quickComment
                            } else {
                                comment += "\n" + quickComment
                            }
                        }) {
                            Text(quickComment)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                }
            }
        }
    }

    private var signatureStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Подпись")
                    .font(.headline)

                Text("Поставьте вашу подпись в области ниже")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            VStack(spacing: 12) {
                Text("Область для подписи:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                SignatureCanvasView(signature: $signature)
                    .frame(height: 250)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(signature == nil ? Color.blue : Color.green, lineWidth: 2)
                    )

                HStack {
                    Button(action: {
                        signature = nil
                    }) {
                        Label("Очистить", systemImage: "arrow.counterclockwise")
                            .font(.subheadline)
                    }

                    Spacer()

                    if signature != nil {
                        Label("Подпись поставлена", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("💡 Совет")
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text("Используйте палец или Apple Pencil для максимально четкой подписи")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
        }
    }

    private var confirmStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)

            Text("Подтверждение")
                .font(.title2)
                .fontWeight(.bold)

            Text("Проверьте данные перед финальным подписанием")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 16) {
                InfoCard(
                    icon: "doc.text.fill",
                    title: "Документ",
                    value: document.name
                )

                if !comment.isEmpty {
                    InfoCard(
                        icon: "text.bubble",
                        title: "Комментарий",
                        value: comment
                    )
                }

                if let signature = signature {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Подпись", systemImage: "signature")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Image(uiImage: signature)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: 80)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }

            VStack(spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "info.circle")
                    Text("Нажимая \"Подписать\", вы подтверждаете согласие с документом")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
    }

    private var quickComments: [String] {
        [
            "Ознакомлен, согласен",
            "Требуется уточнение",
            "Прошу внести изменения",
            "Одобрено"
        ]
    }

    private func stepColor(_ step: SigningStep) -> Color {
        if currentStep == step {
            return .blue
        } else if currentStep > step {
            return .green
        } else {
            return .gray.opacity(0.3)
        }
    }

    private func stepTitle(_ step: SigningStep) -> String {
        switch step {
        case .review: return "Обзор"
        case .comment: return "Комментарий"
        case .signature: return "Подпись"
        case .confirm: return "Подтверждение"
        }
    }

    private var buttonTitle: String {
        switch currentStep {
        case .review: return "Продолжить"
        case .comment: return "Далее"
        case .signature: return "Далее"
        case .confirm: return "Подписать документ"
        }
    }

    private var canProceed: Bool {
        switch currentStep {
        case .review: return true
        case .comment: return comment.count <= 500
        case .signature: return signature != nil
        case .confirm: return true
        }
    }

    private func nextStep() {
        withAnimation {
            switch currentStep {
            case .review: currentStep = .comment
            case .comment: currentStep = .signature
            case .signature: currentStep = .confirm
            case .confirm: break
            }
        }
    }

    private func previousStep() {
        withAnimation {
            switch currentStep {
            case .review: break
            case .comment: currentStep = .review
            case .signature: currentStep = .comment
            case .confirm: currentStep = .signature
            }
        }
    }

    private func signDocument() async {
        isSigning = true
        await onSign(comment.isEmpty ? nil : comment, signature)
        isSigning = false
        dismiss()
    }
}

struct InfoCard: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text(value)
                .font(.body)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct PDFViewerSheet: View {
    let url: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if let pdfURL = URL(string: url) {
                    PDFKitView(url: pdfURL)
                } else {
                    VStack(spacing: 20) {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("Не удалось загрузить документ")
                            .font(.headline)
                    }
                }
            }
            .navigationTitle("Документ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PDFKitView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical

        if let document = PDFDocument(url: url) {
            pdfView.document = document
        }

        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
    }
}

extension DocumentSigningView.SigningStep: Comparable {
    static func < (lhs: DocumentSigningView.SigningStep, rhs: DocumentSigningView.SigningStep) -> Bool {
        let order: [DocumentSigningView.SigningStep] = [.review, .comment, .signature, .confirm]
        guard let lhsIndex = order.firstIndex(of: lhs),
              let rhsIndex = order.firstIndex(of: rhs) else {
            return false
        }
        return lhsIndex < rhsIndex
    }
}
