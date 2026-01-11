//
//  Project.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 09.12.2025.
//

import Foundation

struct ProjectPreview: Identifiable, Codable, Hashable {
    let id: Int64
    let title: String
    let price: Int
    let square: Int
    let floorsCount: Int
    let mainImage: String

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        return "\(formatter.string(from: NSNumber(value: price)) ?? "") ₽"
    }
}

struct ProjectFull: Identifiable, Codable, Hashable {
    let id: Int64
    let title: String
    let price: Int
    let square: Int
    let floorsCount: Int
    let description: String
    let roomsCount: Int
    let foundation: String
    let wallMaterials: String
    let roofMaterials: String
    let images: [String]

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        return "\(formatter.string(from: NSNumber(value: price)) ?? "") ₽"
    }
}
