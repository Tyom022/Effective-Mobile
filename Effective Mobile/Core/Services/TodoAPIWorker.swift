//
//  TodoAPIWorker.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

protocol TodoAPIWorkingLogic: AnyObject {
    func fetchTodos(completion: @escaping (Result<[TaskItem], Error>) -> Void)
}

final class TodoAPIWorker: TodoAPIWorkingLogic {
    private let session: URLSession
    private let endpoint: URL
    private let workQueue: DispatchQueue

    init(
        session: URLSession = .shared,
        endpoint: URL = URL(string: "https://dummyjson.com/todos")!,
        workQueue: DispatchQueue = DispatchQueue(label: "com.effectivemobile.tasks.api", qos: .userInitiated)
    ) {
        self.session = session
        self.endpoint = endpoint
        self.workQueue = workQueue
    }

    func fetchTodos(completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        workQueue.async { [weak self] in
            guard let self else { return }
            let task = self.session.dataTask(with: self.endpoint) { data, _, error in
                if let error {
                    DispatchQueue.main.async { completion(.failure(error)) }
                    return
                }
                guard let data else {
                    DispatchQueue.main.async { completion(.failure(URLError(.badServerResponse))) }
                    return
                }
                do {
                    let response = try Self.decodeResponse(from: data)
                    let items = response.todos.map { Self.mapToTaskItem($0) }
                    DispatchQueue.main.async { completion(.success(items)) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(error)) }
                }
            }
            task.resume()
        }
    }

    nonisolated private static func decodeResponse(from data: Data) throws -> TodoListAPIResponse {
        try JSONDecoder().decode(TodoListAPIResponse.self, from: data)
    }

    private static func mapToTaskItem(_ apiItem: TodoAPIItem) -> TaskItem {
        let description = defaultDescription(for: apiItem.todo)
        let createdAt = Date().addingTimeInterval(-Double(apiItem.id) * 86_400)
        return TaskItem(
            title: apiItem.todo,
            taskDescription: description,
            createdAt: createdAt,
            isCompleted: apiItem.completed,
            remoteId: apiItem.id
        )
    }

    private static func defaultDescription(for title: String) -> String {
        "Описание задачи: \(title)."
    }
}
