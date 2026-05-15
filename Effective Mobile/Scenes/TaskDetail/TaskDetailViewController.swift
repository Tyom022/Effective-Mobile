//
//  TaskDetailViewController.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

protocol TaskDetailDisplayLogic: AnyObject {
    func displayContent(viewModel: TaskDetail.Load.ViewModel)
    func displaySaveResult(viewModel: TaskDetail.Save.ViewModel)
    func displayValidationError(viewModel: TaskDetail.ValidationError.ViewModel)
}

final class TaskDetailViewController: UIViewController {
    var interactor: TaskDetailBusinessLogic?
    var router: TaskDetailRoutingLogic?

    private let backButton = UIButton(type: .system)
    private let titleTextView = UITextView()
    private let dateLabel = UILabel()
    private let descriptionTextView = UITextView()
    private var didApplyInitialContent = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        interactor?.load(request: TaskDetail.Load.Request())
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutViews()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent {
            saveCurrentInput()
        }
    }

    private func setupUI() {
        view.backgroundColor = AppColors.background

        var backConfig = UIButton.Configuration.plain()
        backConfig.title = "Назад"
        backConfig.image = UIImage(systemName: "chevron.left")
        backConfig.imagePadding = 6
        backConfig.imagePlacement = .leading
        backConfig.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
        backConfig.baseForegroundColor = AppColors.accent
        backButton.configuration = backConfig
        backButton.contentHorizontalAlignment = .leading
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)

        titleTextView.backgroundColor = .clear
        titleTextView.font = .systemFont(ofSize: 34, weight: .bold)
        titleTextView.textColor = AppColors.primaryText
        titleTextView.isScrollEnabled = false
        titleTextView.textContainerInset = .zero
        titleTextView.textContainer.lineFragmentPadding = 0

        dateLabel.font = .systemFont(ofSize: 14, weight: .regular)
        dateLabel.textColor = AppColors.secondaryText

        descriptionTextView.backgroundColor = .clear
        descriptionTextView.font = .systemFont(ofSize: 17, weight: .regular)
        descriptionTextView.textColor = AppColors.primaryText
        descriptionTextView.isScrollEnabled = true
        descriptionTextView.textContainerInset = .zero
        descriptionTextView.textContainer.lineFragmentPadding = 0

        view.addSubview(backButton)
        view.addSubview(titleTextView)
        view.addSubview(dateLabel)
        view.addSubview(descriptionTextView)
    }

    private func layoutViews() {
        let safeTop = view.safeAreaInsets.top
        let safeBottom = view.safeAreaInsets.bottom
        let horizontalPadding: CGFloat = 20

        backButton.pin
            .top(safeTop + 8)
            .left(8)
            .height(32)
            .width(100)
            .layout()

        let titleWidth = view.bounds.width - horizontalPadding * 2
        let titleHeight = titleTextView.sizeThatFits(
            CGSize(width: titleWidth, height: .greatestFiniteMagnitude)
        ).height

        titleTextView.pin
            .below(backButton, spacing: 20)
            .left(horizontalPadding)
            .right(horizontalPadding)
            .height(max(titleHeight, 40))
            .layout()

        dateLabel.pin
            .below(titleTextView, spacing: 8)
            .left(horizontalPadding)
            .right(horizontalPadding)
            .height(20)
            .layout()

        descriptionTextView.pin
            .below(dateLabel, spacing: 16)
            .left(horizontalPadding)
            .right(horizontalPadding)
            .bottom(safeBottom + 16)
            .layout()
    }

    @objc private func backTapped() {
        router?.routeBack()
    }

    private func saveCurrentInput() {
        interactor?.save(request: TaskDetail.Save.Request(
            title: titleTextView.text ?? "",
            description: descriptionTextView.text ?? ""
        ))
    }
}

extension TaskDetailViewController: TaskDetailDisplayLogic {
    func displayContent(viewModel: TaskDetail.Load.ViewModel) {
        guard !didApplyInitialContent else { return }
        didApplyInitialContent = true
        titleTextView.text = viewModel.title
        descriptionTextView.text = viewModel.description
        dateLabel.text = viewModel.dateText
        if viewModel.title.isEmpty {
            titleTextView.becomeFirstResponder()
        }
    }

    func displaySaveResult(viewModel: TaskDetail.Save.ViewModel) {
        if let message = viewModel.message {
            let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }

    func displayValidationError(viewModel: TaskDetail.ValidationError.ViewModel) {
        let alert = UIAlertController(title: nil, message: viewModel.message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
