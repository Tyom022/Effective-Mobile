//
//  TaskDetail.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

enum TaskDetail {
    enum Mode {
        case create
        case edit(TaskItem)
    }

    enum Load {
        struct Request {}
        struct Response {
            let title: String
            let description: String
            let dateText: String
        }
        struct ViewModel {
            let title: String
            let description: String
            let dateText: String
        }
    }

    enum Save {
        struct Request {
            let title: String
            let description: String
        }
        struct Response {
            let success: Bool
            let message: String?
        }
        struct ViewModel {
            let shouldDismiss: Bool
            let message: String?
        }
    }

    enum ValidationError {
        struct Response {
            let message: String
        }
        struct ViewModel {
            let message: String
        }
    }
}
