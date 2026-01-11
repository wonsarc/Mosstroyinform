//
//  AuthManager.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import Foundation
import Combine

@MainActor
class AuthManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?

    private let accessTokenKey = "accessToken"
    private let refreshTokenKey = "refreshToken"

    static let shared = AuthManager()

    private init() {
        checkAuth()
    }

    var accessToken: String? {
        get { UserDefaults.standard.string(forKey: accessTokenKey) }
        set {
            if let token = newValue {
                UserDefaults.standard.set(token, forKey: accessTokenKey)
                isAuthenticated = true
            } else {
                UserDefaults.standard.removeObject(forKey: accessTokenKey)
                isAuthenticated = false
            }
        }
    }

    var refreshToken: String? {
        get { UserDefaults.standard.string(forKey: refreshTokenKey) }
        set {
            if let token = newValue {
                UserDefaults.standard.set(token, forKey: refreshTokenKey)
            } else {
                UserDefaults.standard.removeObject(forKey: refreshTokenKey)
            }
        }
    }

    private func checkAuth() {
        isAuthenticated = accessToken != nil
    }

    func saveTokens(accessToken: String, refreshToken: String) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
    }

    func logout() {
        accessToken = nil
        refreshToken = nil
        currentUser = nil
    }
}
