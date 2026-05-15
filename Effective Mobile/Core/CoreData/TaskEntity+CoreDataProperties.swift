//
//  TaskEntity+CoreDataProperties.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation
import CoreData

extension TaskEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<TaskEntity> {
        NSFetchRequest<TaskEntity>(entityName: "TaskEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var taskDescription: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var remoteId: NSNumber?
}

extension TaskEntity {
    func update(from item: TaskItem) {
        id = item.id
        title = item.title
        taskDescription = item.taskDescription
        createdAt = item.createdAt
        isCompleted = item.isCompleted
        if let remoteId = item.remoteId {
            self.remoteId = NSNumber(value: remoteId)
        } else {
            self.remoteId = nil
        }
    }

    func toTaskItem() -> TaskItem? {
        guard let id, let title, let taskDescription, let createdAt else { return nil }
        let remote: Int? = remoteId.map { $0.intValue }
        return TaskItem(
            id: id,
            title: title,
            taskDescription: taskDescription,
            createdAt: createdAt,
            isCompleted: isCompleted,
            remoteId: remote
        )
    }
}
