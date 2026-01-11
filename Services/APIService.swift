//
//  APIService.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 09.12.2025.
//

import Foundation

class APIService {
    static let shared = APIService()

    private let baseURL = "http://localhost:8080/api"

    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    private init() {
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys

        encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .useDefaultKeys
    }

    // MARK: - Generic Request

    private func request<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Encodable? = nil,
        requiresAuth: Bool = true
    ) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if requiresAuth {
            guard let token = await AuthManager.shared.accessToken else {
                throw NetworkError.unauthorized
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            do {
                request.httpBody = try encoder.encode(body)

                if let jsonString = String(data: request.httpBody!, encoding: .utf8) {
                    print("📤 Request body: \(jsonString)")
                }
            } catch {
                print("❌ Encoding error: \(error)")
                throw NetworkError.decodingError
            }
        }

        print("📡 Request: \(method) \(url)")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.unknown
        }

        print("📥 Response status: \(httpResponse.statusCode)")

        guard (200...299).contains(httpResponse.statusCode) else {
            let errorMessage = String(data: data, encoding: .utf8)
            print("❌ Error response: \(errorMessage ?? "no data")")
            throw NetworkError.serverError(httpResponse.statusCode, errorMessage)
        }

        do {
            if let jsonString = String(data: data, encoding: .utf8) {
                print("✅ Response data: \(jsonString)")
            }

            return try decoder.decode(T.self, from: data)
        } catch {
            print("❌ Decoding error: \(error)")
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Raw data: \(jsonString)")
            }
            throw NetworkError.decodingError
        }
    }

    // MARK: - Auth

    func register(request: RegisterRequest) async throws -> AuthResponse {
        try await self.request(
            endpoint: "/auth/register",
            method: "POST",
            body: request,
            requiresAuth: false
        )
    }

    func login(request: LoginRequest) async throws -> AuthResponse {
        try await self.request(
            endpoint: "/auth/login",
            method: "POST",
            body: request,
            requiresAuth: false
        )
    }

    func refresh() async throws -> AuthResponse {
        try await self.request(
            endpoint: "/auth/refresh",
            method: "POST",
            requiresAuth: false
        )
    }

    // MARK: - Projects

    func fetchProjects() async throws -> [ProjectPreview] {
        try await request(endpoint: "/projects")
    }

    func fetchProjectDetail(id: Int64) async throws -> ProjectFull {
        try await request(endpoint: "/projects/\(id)")
    }

    // MARK: - Orders

    func fetchOrders() async throws -> [OrderPreview] {
        try await request(endpoint: "/orders")
    }

    func createOrder(projectId: Int64) async throws -> OrderFull {
        let body = CreateOrderRequest(projectId: projectId)
        return try await request(
            endpoint: "/orders",
            method: "POST",
            body: body
        )
    }

    func fetchOrderDetail(id: Int64) async throws -> OrderFull {
        try await request(endpoint: "/orders/\(id)")
    }

    // MARK: - Stages

    func fetchOrderStages(orderId: Int64) async throws -> [StagePreview] {
        try await request(endpoint: "/orders/\(orderId)/stages")
    }

    func fetchStageDetail(id: Int64) async throws -> StageFull {
        try await request(endpoint: "/stages/\(id)")
    }

    // MARK: - Documents

    func signDocument(id: Int64) async throws -> DocumentFull {
        try await request(
            endpoint: "/documents/\(id)/sign",
            method: "PATCH"
        )
    }

    // MARK: - Test

    func createDemoProjects() async throws -> [ProjectFull] {
        try await request(
            endpoint: "/test/projects",
            method: "POST",
            requiresAuth: false
        )
    }
}
