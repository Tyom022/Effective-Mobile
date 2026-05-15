//
//  CoreDataTaskRepository.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import CoreData
import Foundation

final class CoreDataTaskRepository: TaskRepositoryProtocol {
    private let coreDataStack: CoreDataStackProtocol
    private let workQueue: DispatchQueue

    init(
        coreDataStack: CoreDataStackProtocol = CoreDataStack.shared,
        workQueue: DispatchQueue = DispatchQueue(label: "com.effectivemobile.tasks.repository", qos: .userInitiated)
    ) {
        self.coreDataStack = coreDataStack
        self.workQueue = workQueue
    }

    func fetchAll(completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        performRead(sortDescriptors: [NSSortDescriptor(key: "createdAt", ascending: false)], completion: completion)
    }

    func search(query: String, completion: @escaping (Result<[TaskItem], Error>) -> Void) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            fetchAll(completion: completion)
            return
        }

        workQueue.async { [weak self] in
            guard let self else { return }
            let context = self.coreDataStack.newBackgroundContext()
            context.perform {
                do {
                    let request = TaskEntity.fetchRequest()
                    request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
                    request.predicate = NSPredicate(
                        format: "title CONTAINS[cd] %@ OR taskDescription CONTAINS[cd] %@",
                        trimmed,
                        trimmed
                    )
                    let entities = try context.fetch(request)
                    let items = entities.compactMap { $0.toTaskItem() }
                    DispatchQueue.main.async { completion(.success(items)) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(error)) }
                }
            }
        }
    }

    func create(_ item: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        workQueue.async { [weak self] in
            guard let self else { return }
            let context = self.coreDataStack.newBackgroundContext()
            context.perform {
                do {
                    let entity = TaskEntity(context: context)
                    entity.update(from: item)
                    try self.coreDataStack.save(context: context)
                    DispatchQueue.main.async { completion(.success(item)) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(error)) }
                }
            }
        }
    }

    func update(_ item: TaskItem, completion: @escaping (Result<TaskItem, Error>) -> Void) {
        workQueue.async { [weak self] in
            guard let self else { return }
            let context = self.coreDataStack.newBackgroundContext()
            context.perform {
                do {
                    guard let entity = try self.fetchEntity(id: item.id, in: context) else {
                        DispatchQueue.main.async { completion(.failure(TaskRepositoryError.notFound)) }
                        return
                    }
                    entity.update(from: item)
                    try self.coreDataStack.save(context: context)
                    DispatchQueue.main.async { completion(.success(item)) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(error)) }
                }
            }
        }
    }

    func delete(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        workQueue.async { [weak self] in
            guard let self else { return }
            let context = self.coreDataStack.newBackgroundContext()
            context.perform {
                do {
                    guard let entity = try self.fetchEntity(id: id, in: context) else {
                        DispatchQueue.main.async { completion(.failure(TaskRepositoryError.notFound)) }
                        return
                    }
                    context.delete(entity)
                    try self.coreDataStack.save(context: context)
                    DispatchQueue.main.async { completion(.success(())) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(error)) }
                }
            }
        }
    }

    func count(completion: @escaping (Result<Int, Error>) -> Void) {
        workQueue.async { [weak self] in
            guard let self else { return }
            let context = self.coreDataStack.newBackgroundContext()
            context.perform {
                do {
                    let request = TaskEntity.fetchRequest()
                    let count = try context.count(for: request)
                    DispatchQueue.main.async { completion(.success(count)) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(error)) }
                }
            }
        }
    }

    func importTasks(_ items: [TaskItem], completion: @escaping (Result<Void, Error>) -> Void) {
        workQueue.async { [weak self] in
            guard let self else { return }
            let context = self.coreDataStack.newBackgroundContext()
            context.perform {
                do {
                    for item in items {
                        let entity = TaskEntity(context: context)
                        entity.update(from: item)
                    }
                    try self.coreDataStack.save(context: context)
                    DispatchQueue.main.async { completion(.success(())) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(error)) }
                }
            }
        }
    }

    func hasTasks(completion: @escaping (Bool) -> Void) {
        count { result in
            switch result {
            case .success(let count):
                completion(count > 0)
            case .failure:
                completion(false)
            }
        }
    }

    private func performRead(
        sortDescriptors: [NSSortDescriptor],
        completion: @escaping (Result<[TaskItem], Error>) -> Void
    ) {
        workQueue.async { [weak self] in
            guard let self else { return }
            let context = self.coreDataStack.newBackgroundContext()
            context.perform {
                do {
                    let request = TaskEntity.fetchRequest()
                    request.sortDescriptors = sortDescriptors
                    let entities = try context.fetch(request)
                    let items = entities.compactMap { $0.toTaskItem() }
                    DispatchQueue.main.async { completion(.success(items)) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(error)) }
                }
            }
        }
    }

    private func fetchEntity(id: UUID, in context: NSManagedObjectContext) throws -> TaskEntity? {
        let request = TaskEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        return try context.fetch(request).first
    }
}
