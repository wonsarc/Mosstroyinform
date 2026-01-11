//
//  Stage.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import Foundation

struct StagePreview: Identifiable, Codable, Hashable {
    let id: Int64
    let title: String
    let stageStatus: String

    var isCompleted: Bool {
        stageStatus == "COMPLETED"
    }
}

struct StageFull: Identifiable, Codable, Hashable {
    let id: Int64
    let title: String
    let stageStatus: String
    let description: String
    let photos: [String]
    var documents: [DocumentFull]

    var isCompleted: Bool {
        stageStatus == "COMPLETED"
    }

    var pendingDocuments: [DocumentFull] {
        documents.filter { !$0.signed }
    }

    var allDocumentsSigned: Bool {
        !documents.isEmpty && documents.allSatisfy { $0.signed }
    }
}
