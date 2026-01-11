//
//  LoginView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    let switchToRegister: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()

                VStack(spacing: 8) {
                    Image(systemName: "house.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)

                    Text("Mosstroyinform")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Управление строительством")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.bottom, 40)

                VStack(spacing: 16) {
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

                    Button(action: login) {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Войти")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .disabled(isLoading || email.isEmpty || password.isEmpty)
                }
                .padding(.horizontal, 32)

                Spacer()

                Button(action: switchToRegister) {
                    Text("Нет аккаунта? ")
                        .foregroundColor(.secondary)
                    + Text("Зарегистрироваться")
                        .foregroundColor(.blue)
                        .fontWeight(.semibold)
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("")
        }
    }

    private func login() {
        Task {
            isLoading = true
            errorMessage = nil

            do {
                let request = LoginRequest(email: email, password: password)
                let response = try await APIService.shared.login(request: request)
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
