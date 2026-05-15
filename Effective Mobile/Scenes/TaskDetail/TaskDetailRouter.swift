//
//  TaskDetailRouter.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

protocol TaskDetailRoutingLogic: AnyObject {
    func routeBack()
}

final class TaskDetailRouter: TaskDetailRoutingLogic {
    weak var viewController: UIViewController?

    func routeBack() {
        viewController?.navigationController?.popViewController(animated: true)
    }
}
