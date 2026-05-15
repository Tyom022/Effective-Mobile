//
//  TaskListConfigurator.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

enum TaskListConfigurator {
    static func buildScene() -> UIViewController {
        let viewController = TaskListViewController()
        let presenter = TaskListPresenter()
        let repository = CoreDataTaskRepository()
        let importService = FirstLaunchImportService(
            repository: repository,
            apiWorker: TodoAPIWorker()
        )
        let interactor = TaskListInteractor(repository: repository, importService: importService)
        let router = TaskListRouter()
        viewController.interactor = interactor
        viewController.router = router
        presenter.viewController = viewController
        interactor.presenter = presenter
        router.viewController = viewController
        router.dataStore = interactor
        return UINavigationController(rootViewController: viewController)
    }
}
