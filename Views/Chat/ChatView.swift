//
//  ChatView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI
import Combine

struct ChatView: View {
    let orderId: Int64
    @StateObject private var viewModel: ChatViewModel
    @FocusState private var isInputFocused: Bool
    @Environment(\.dismiss) private var dismiss

    init(orderId: Int64) {
        self.orderId = orderId
        _viewModel = StateObject(wrappedValue: ChatViewModel(orderId: orderId))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            ChatMessageBubble(message: message)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.messages.count) { _ in
                    if let lastMessage = viewModel.messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
                .onAppear {
                    if let lastMessage = viewModel.messages.last {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                }
            }

            Divider()

            HStack(spacing: 12) {
                Button(action: {
                }) {
                    Image(systemName: "photo")
                        .font(.title3)
                        .foregroundColor(.blue)
                }

                TextField("Сообщение", text: $viewModel.messageText, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                    .lineLimit(1...5)
                    .focused($isInputFocused)

                Button(action: {
                    viewModel.sendMessage()
                }) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundColor(viewModel.messageText.isEmpty ? .gray : .blue)
                }
                .disabled(viewModel.messageText.isEmpty)
            }
            .padding()
            .background(Color(.systemBackground))
        }
        .navigationTitle("Чат с менеджером")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    Text("Онлайн")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .onAppear {
            viewModel.loadMessages()
        }
    }
}

// MARK: - ViewModel

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var messageText = ""

    let orderId: Int64

    init(orderId: Int64) {
        self.orderId = orderId
    }

    func loadMessages() {
        messages = [
            ChatMessage(
                id: UUID().uuidString,
                text: "Здравствуйте! Я ваш персональный менеджер Алексей. Буду сопровождать вас на всех этапах строительства.",
                senderId: "manager-1",
                senderName: "Алексей",
                timestamp: Date().addingTimeInterval(-86400 * 7),
                isFromUser: false,
                imageURL: nil
            ),
            ChatMessage(
                id: UUID().uuidString,
                text: "Здравствуйте! Когда планируется начало работ?",
                senderId: "user-1",
                senderName: "Вы",
                timestamp: Date().addingTimeInterval(-86400 * 7 + 3600),
                isFromUser: true,
                imageURL: nil
            ),
            ChatMessage(
                id: UUID().uuidString,
                text: "После подписания всех документов начнем подготовку участка в течение 3-5 рабочих дней.",
                senderId: "manager-1",
                senderName: "Алексей",
                timestamp: Date().addingTimeInterval(-86400 * 7 + 7200),
                isFromUser: false,
                imageURL: nil
            ),
            ChatMessage(
                id: UUID().uuidString,
                text: "Отлично, спасибо!",
                senderId: "user-1",
                senderName: "Вы",
                timestamp: Date().addingTimeInterval(-86400 * 7 + 7300),
                isFromUser: true,
                imageURL: nil
            ),
            ChatMessage(
                id: UUID().uuidString,
                text: "Сегодня завершили заливку фундамента. Все идет по плану! 🏗️",
                senderId: "manager-1",
                senderName: "Алексей",
                timestamp: Date().addingTimeInterval(-86400 * 2),
                isFromUser: false,
                imageURL: nil
            ),
            ChatMessage(
                id: UUID().uuidString,
                text: "Выглядит отлично! Когда будет следующий этап?",
                senderId: "user-1",
                senderName: "Вы",
                timestamp: Date().addingTimeInterval(-86400 * 2 + 1800),
                isFromUser: true,
                imageURL: nil
            ),
            ChatMessage(
                id: UUID().uuidString,
                text: "После полного застывания бетона, через 7 дней начнем возведение стен. Держу вас в курсе!",
                senderId: "manager-1",
                senderName: "Алексей",
                timestamp: Date().addingTimeInterval(-86400 * 1),
                isFromUser: false,
                imageURL: nil
            )
        ]
    }

    func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        let text = messageText
        messageText = ""

        let userMessage = ChatMessage(
            id: UUID().uuidString,
            text: text,
            senderId: "user-1",
            senderName: "Вы",
            timestamp: Date(),
            isFromUser: true,
            imageURL: nil
        )
        messages.append(userMessage)

        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)

            let responses = [
                "Спасибо за ваше сообщение! Уточняю информацию и свяжусь с вами в ближайшее время.",
                "Хороший вопрос! Сейчас проверю детали и отвечу вам.",
                "Понял вас. Передаю информацию бригадиру и вернусь с ответом.",
                "Отлично! Учтем ваши пожелания.",
                "Благодарю за обратную связь! Это важно для нас."
            ]

            let responseMessage = ChatMessage(
                id: UUID().uuidString,
                text: responses.randomElement() ?? "Спасибо за сообщение!",
                senderId: "manager-1",
                senderName: "Алексей",
                timestamp: Date(),
                isFromUser: false,
                imageURL: nil
            )

            await MainActor.run {
                messages.append(responseMessage)
            }
        }
    }
}

// MARK: - Models

struct ChatMessage: Identifiable, Hashable {
    let id: String
    let text: String
    let senderId: String
    let senderName: String
    let timestamp: Date
    let isFromUser: Bool
    let imageURL: String?

    var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }

    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: timestamp)
    }
}

// MARK: - Message Bubble

struct ChatMessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if !message.isFromUser {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 36, height: 36)
                    .overlay(
                        Text(String(message.senderName.prefix(1)))
                            .font(.headline)
                            .foregroundColor(.white)
                    )
                    .shadow(color: .blue.opacity(0.3), radius: 4, x: 0, y: 2)
            }

            if message.isFromUser {
                Spacer(minLength: 50)
            }

            VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 4) {
                if !message.isFromUser {
                    Text(message.senderName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.leading, 4)
                }

                VStack(alignment: .leading, spacing: 8) {
                    if let imageURL = message.imageURL {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 150)
                            .cornerRadius(12)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.title)
                                    .foregroundColor(.gray)
                            )
                    }

                    Text(message.text)
                        .font(.body)
                        .foregroundColor(message.isFromUser ? .white : .primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    message.isFromUser
                    ? AnyView(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    : AnyView(Color(.systemGray5))
                )
                .cornerRadius(20)
                .shadow(
                    color: message.isFromUser ? Color.blue.opacity(0.3) : Color.black.opacity(0.05),
                    radius: 8,
                    x: 0,
                    y: 4
                )

                Text(message.timeString)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
            }

            if !message.isFromUser {
                Spacer(minLength: 50)
            }

            if message.isFromUser {
                Circle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 36, height: 36)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.headline)
                            .foregroundColor(.gray)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
        }
    }
}
