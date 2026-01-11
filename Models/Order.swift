//
//  Order.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import Foundation

struct OrderPreview: Identifiable, Codable, Hashable {
    let id: Int64
    let status: String
    let title: String
}

struct OrderFull: Identifiable, Codable, Hashable {
    let id: Int64
    let status: String
    let title: String
    let streamUrl: String?
    let stages: [StagePreview]

    var currentStage: StagePreview? {
        stages.first { $0.stageStatus != "COMPLETED" }
    }
    
    var progress: Double {
        let completed = stages.filter { $0.stageStatus == "COMPLETED" }.count
        return stages.isEmpty ? 0 : Double(completed) / Double(stages.count)
    }
}

struct CreateOrderRequest: Codable {
    let projectId: Int64
}
