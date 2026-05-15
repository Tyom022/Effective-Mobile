//
//  TaskItem.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//


import Foundation

struct TaskItem: Equatable {
    let id: UUID
    var title: String
    var taskDescription: String
    var createdAt: Date
    var isCompleted: Bool
    var remoteId: Int?

    init(
        id: UUID = UUID(),
        title: String,
        taskDescription: String,
        createdAt: Date = Date(),
        isCompleted: Bool = false,
        remoteId: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.taskDescription = taskDescription
        self.createdAt = createdAt
        self.isCompleted = isCompleted
        self.remoteId = remoteId
    }
}
