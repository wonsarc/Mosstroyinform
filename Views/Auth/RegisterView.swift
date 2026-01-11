//
//  RegisterView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var email = ""
    @State private var password = ""
    @State private var name = ""
    @State private var surname = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    let switchToLogin: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Image(systemName: "house.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)

                        Text("Регистрация")
                            .font(.title)
                            .fontWeight(.bold)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)

                    VStack(spacing: 16) {
                        TextField("Имя", text: $name)
                            .textFieldStyle(.roundedBorder)

                        TextField("Фамилия", text: $surname)
                            .textFieldStyle(.roundedBorder)

                        TextField("Email", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()

                        SecureField("Пароль", text: $password)
                            .textFieldStyle(.roundedBorder)

                        if let errorMessage = errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                        }

                        Button(action: register) {
                            if isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Создать аккаунт")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .disabled(isLoading || !isValid)
                    }
                    .padding(.horizontal, 32)

                    Button(action: switchToLogin) {
                        Text("Уже есть аккаунт? ")
                            .foregroundColor(.secondary)
                        + Text("Войти")
                            .foregroundColor(.blue)
                            .fontWeight(.semibold)
                    }
                    .padding(.top, 20)
                }
            }
        }
    }

    private var isValid: Bool {
        !email.isEmpty && !password.isEmpty && !name.isEmpty && !surname.isEmpty
    }

    private func register() {
        Task {
            isLoading = true
            errorMessage = nil

            do {
                let request = RegisterRequest(
                    email: email,
                    password: password,
                    name: name,
                    surname: surname
                )
                let response = try await APIService.shared.register(request: request)
                authManager.saveTokens(
                    accessToken: response.accessToken,
                    refreshToken: response.refreshToken
                )
            } catch {
                errorMessage = error.localizedDescription
            }

            isLoading = false
        }
    }
}
