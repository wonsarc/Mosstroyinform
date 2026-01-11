//
//  Auth.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import Foundation

struct RegisterRequest: Codable {
    let email: String
    let password: String
    let name: String
    let surname: String
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct AuthResponse: Codable {
    let accessToken: String
    let refreshToken: String
}

struct User: Codable {
    let email: String
    let name: String
    let surname: String
}
