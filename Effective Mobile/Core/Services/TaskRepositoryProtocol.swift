//
//  TaskRepositoryProtocol.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

enum TaskRepositoryError: Error, Equatable {
    case notFound
    case saveFailed
}

protocol TaskRepositoryProtocol: AnyObject {
    func fetchAll(completion: @escaping (Result<[TaskItem], Error>) -> Void)
    func search(query: String, completion: @escaping (Result<[TaskItem], Error>) -> Void)
    func create(_ item: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void)
    func update(_ item: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void)
    func delete(id: UUID, completion: @escaping (Result<Void, Error>) -> Void)
    func count(completion: @escaping (Result<Int, Error>) -> Void)
    func importTasks(_ items: [TaskItem], completion: @escaping (Result<Void, Error>) -> Void)
    func hasTasks(completion: @escaping (Bool) -> Void)
}
