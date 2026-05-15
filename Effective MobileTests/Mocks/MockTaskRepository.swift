import Foundation
@testable import Effective_Mobile

final class MockTaskRepository: TaskRepositoryProtocol {
    var tasks: [TaskItem] = []
    var shouldFail = false

    func fetchAll(completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        deliver { completion(.success(self.tasks)) }
    }

    func search(query: String, completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        deliver {
            if self.shouldFail {
                completion(.failure(TaskRepositoryError.saveFailed))
                return
            }
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            let result: [TaskItem]
            if trimmed.isEmpty {
                result = self.tasks
            } else {
                result = self.tasks.filter {
                    $0.title.localizedCaseInsensitiveContains(trimmed)
                        || $0.taskDescription.localizedCaseInsensitiveContains(trimmed)
                }
            }
            completion(.success(result))
        }
    }

    func create(_ item: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        deliver {
            if self.shouldFail {
                completion(.failure(TaskRepositoryError.saveFailed))
            } else {
                self.tasks.append(item)
                completion(.success(item))
            }
        }
    }

    func update(_ item: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        deliver {
            if self.shouldFail {
                completion(.failure(TaskRepositoryError.saveFailed))
                return
            }
            guard let index = self.tasks.firstIndex(where: { $0.id == item.id }) else {
                completion(.failure(TaskRepositoryError.notFound))
                return
            }
            self.tasks[index] = item
            completion(.success(item))
        }
    }

    func delete(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        deliver {
            if self.shouldFail {
                completion(.failure(TaskRepositoryError.saveFailed))
                return
            }
            self.tasks.removeAll { $0.id == id }
            completion(.success(()))
        }
    }

    func count(completion: @escaping (Result<Int, Error>) -> Void) {
        deliver { completion(.success(self.tasks.count)) }
    }

    func importTasks(_ items: [TaskItem], completion: @escaping (Result<Void, Error>) -> Void) {
        deliver {
            if self.shouldFail {
                completion(.failure(TaskRepositoryError.saveFailed))
            } else {
                self.tasks.append(contentsOf: items)
                completion(.success(()))
            }
        }
    }

    func hasTasks(completion: @escaping (Bool) -> Void) {
        deliver { completion(!self.tasks.isEmpty) }
    }

    private func deliver(_ block: @escaping () -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            block()
        }
    }
}
