//
//  TaskListModels.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

enum TaskList {
    enum Load {
        struct Request {}
        struct Response {
            let tasks: [TaskItem]
            let totalCount: Int
        }
        struct ViewModel {
            let rows: [TaskRowViewModel]
            let footerText: String
        }
    }

    enum Search {
        struct Request {
            let query: String
        }
        typealias Response = Load.Response
        typealias ViewModel = Load.ViewModel
    }

    enum ToggleComplete {
        struct Request {
            let taskId: UUID
        }
        struct Response {
            let tasks: [TaskItem]
            let totalCount: Int
        }
        typealias ViewModel = Load.ViewModel
    }

    enum Delete {
        struct Request {
            let taskId: UUID
        }
        struct Response {
            let tasks: [TaskItem]
            let totalCount: Int
        }
        typealias ViewModel = Load.ViewModel
    }

    enum ErrorState {
        struct Response {
            let message: String
        }
        struct ViewModel {
            let message: String
        }
    }

    struct TaskRowViewModel: Equatable {
        let id: UUID
        let title: String
        let description: String
        let dateText: String
        let isCompleted: Bool
    }
}
