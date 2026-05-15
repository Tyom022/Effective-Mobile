//
//  TodoListAPIResponse.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

struct TodoListAPIResponse: Decodable {
    let todos: [TodoAPIItem]
    let total: Int
    let skip: Int
    let limit: Int
}

struct TodoAPIItem: Decodable {
    let id: Int
    let todo: String
    let completed: Bool
    let userId: Int
}
