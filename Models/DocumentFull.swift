//
//  Document.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 09.12.2025.
//

import Foundation

struct DocumentFull: Identifiable, Codable, Hashable {
    let id: Int64
    let name: String
    let url: String
    var signed: Bool
}
