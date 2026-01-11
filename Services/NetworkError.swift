//
//  NetworkError.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case serverError(Int, String?)
    case unauthorized
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный URL"
        case .noData:
            return "Нет данных"
        case .decodingError:
            return "Ошибка парсинга данных"
        case .serverError(let code, let message):
            return "Ошибка сервера (\(code)): \(message ?? "Неизвестная ошибка")"
        case .unauthorized:
            return "Требуется авторизация"
        case .unknown:
            return "Неизвестная ошибка"
        }
    }
}
