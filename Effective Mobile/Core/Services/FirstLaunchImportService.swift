//
//  FirstLaunchImportService.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

protocol FirstLaunchImportingLogic: AnyObject {
    func importIfNeeded(completion: @escaping (Result<Void, Error>) -> Void)
}

final class FirstLaunchImportService: FirstLaunchImportingLogic {
    private let repository: TaskRepositoryProtocol
    private let apiWorker: TodoAPIWorkingLogic
    private let defaults: UserDefaults
    private let importKey = "didImportTodosFromAPI"

    init(
        repository: TaskRepositoryProtocol,
        apiWorker: TodoAPIWorkingLogic,
        defaults: UserDefaults = .standard
    ) {
        self.repository = repository
        self.apiWorker = apiWorker
        self.defaults = defaults
    }

    func importIfNeeded(completion: @escaping (Result<Void, Error>) -> Void) {
        if defaults.bool(forKey: importKey) {
            completion(.success(()))
            return
        }

        repository.hasTasks { [weak self] hasTasks in
            guard let self else { return }
            if hasTasks {
                self.defaults.set(true, forKey: self.importKey)
                completion(.success(()))
                return
            }

            self.apiWorker.fetchTodos { result in
                switch result {
                case .success(let items):
                    self.repository.importTasks(items) { importResult in
                        if case .success = importResult {
                            self.defaults.set(true, forKey: self.importKey)
                        }
                        completion(importResult)
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }
}
