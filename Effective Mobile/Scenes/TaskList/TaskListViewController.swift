//
//  TaskListViewController.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

protocol TaskListDisplayLogic: AnyObject {
    func displayTasks(viewModel: TaskList.Load.ViewModel)
    func displayError(viewModel: TaskList.ErrorState.ViewModel)
}

final class TaskListViewController: UIViewController {
    var interactor: TaskListBusinessLogic?
    var router: (TaskListRoutingLogic & TaskListDataPassing)?

    private var rows: [TaskList.TaskRowViewModel] = []
    private let titleLabel = UILabel()
    private let searchBar = TaskSearchBarView()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let bottomBar = UIView()
    private let bottomBarSeparator = UIView()
    private let footerLabel = UILabel()
    private let addButton = UIButton(type: .system)

    private let bottomBarContentHeight: CGFloat = 88
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    private var contextMenuOverlay: TaskListContextMenuOverlay?
    private var contextMenuTaskId: UUID?
    private weak var contextMenuCell: TaskTableViewCell?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        interactor?.loadTasks(request: TaskList.Load.Request())
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        interactor?.loadTasks(request: TaskList.Load.Request())
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutViews()
    }

    private func setupUI() {
        view.backgroundColor = AppColors.background

        titleLabel.text = "Задачи"
        titleLabel.font = .systemFont(ofSize: 34, weight: .bold)
        titleLabel.textColor = AppColors.primaryText

        searchBar.delegate = self

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TaskTableViewCell.self, forCellReuseIdentifier: TaskTableViewCell.reuseIdentifier)
        tableView.keyboardDismissMode = .onDrag

        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleTableLongPress(_:)))
        longPress.minimumPressDuration = 0.45
        tableView.addGestureRecognizer(longPress)

        footerLabel.font = .systemFont(ofSize: 17, weight: .medium)
        footerLabel.textColor = AppColors.primaryText
        footerLabel.textAlignment = .center

        let addConfig = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
        let addImage = UIImage(systemName: "square.and.pencil", withConfiguration: addConfig)?
            .withRenderingMode(.alwaysTemplate)
        addButton.setImage(addImage, for: .normal)
        addButton.tintColor = AppColors.accent
        addButton.addTarget(self, action: #selector(addTapped), for: .touchUpInside)

        bottomBar.backgroundColor = AppColors.toolbarBackground
        bottomBarSeparator.backgroundColor = AppColors.separator

        activityIndicator.color = AppColors.accent
        activityIndicator.hidesWhenStopped = true

        view.addSubview(titleLabel)
        view.addSubview(searchBar)
        view.addSubview(tableView)
        view.addSubview(bottomBar)
        bottomBar.addSubview(bottomBarSeparator)
        bottomBar.addSubview(footerLabel)
        bottomBar.addSubview(addButton)
        view.addSubview(activityIndicator)
        view.bringSubviewToFront(bottomBar)
    }

    private func layoutViews() {
        let safeTop = view.safeAreaInsets.top
        let safeBottom = view.safeAreaInsets.bottom
        let horizontalPadding: CGFloat = 20

        titleLabel.pin
            .top(safeTop + 8)
            .left(horizontalPadding)
            .right(horizontalPadding)
            .height(44)
            .layout()

        searchBar.pin
            .below(titleLabel, spacing: 10)
            .left(horizontalPadding)
            .right(horizontalPadding)
            .height(36)
            .layout()

        bottomBar.pin
            .left(0)
            .right(0)
            .bottom(safeBottom)
            .height(bottomBarContentHeight)
            .layout()

        tableView.pin
            .below(searchBar, spacing: 8)
            .left(0)
            .right(0)
            .bottom(bottomBarContentHeight + safeBottom)
            .layout()

        bottomBarSeparator.pin
            .left(0)
            .right(0)
            .top(0)
            .height(0.5)
            .layout()

        footerLabel.pin
            .left(0)
            .right(0)
            .height(22)
            .layout()
        footerLabel.center.y = bottomBar.bounds.midY

        addButton.pin
            .right(horizontalPadding)
            .width(44)
            .height(44)
            .layout()
        addButton.center.y = bottomBar.bounds.midY
        bottomBar.bringSubviewToFront(addButton)

        activityIndicator.pin
            .layout()
        activityIndicator.center = CGPoint(x: view.bounds.midX, y: view.bounds.midY)
    }

    @objc private func addTapped() {
        router?.routeToCreateTask()
    }

    @objc private func handleTableLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        let location = gesture.location(in: tableView)
        guard
            let indexPath = tableView.indexPathForRow(at: location),
            let cell = tableView.cellForRow(at: indexPath) as? TaskTableViewCell
        else { return }

        let row = rows[indexPath.row]
        showContextMenu(for: row, cell: cell)
    }

    private func prepareEdit(taskId: UUID) {
        interactor?.selectTask(id: taskId)
        router?.routeToEditTask()
    }

    private func shareTask(taskId: UUID) {
        guard let task = interactor?.task(for: taskId) else { return }
        router?.routeToShare(task: task)
    }

    private func showContextMenu(for row: TaskList.TaskRowViewModel, cell: TaskTableViewCell) {
        dismissContextMenu(animated: false)

        let sourceFrame = cell.convert(cell.bounds, to: view)
        let overlay = TaskListContextMenuOverlay()
        overlay.delegate = self
        contextMenuOverlay = overlay
        contextMenuTaskId = row.id
        contextMenuCell = cell

        tableView.isScrollEnabled = false
        overlay.present(from: sourceFrame, viewModel: row, in: view, sourceCell: cell)
        view.bringSubviewToFront(overlay)

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    private func dismissContextMenu(animated: Bool = true) {
        contextMenuCell?.isHidden = false
        contextMenuCell = nil
        contextMenuTaskId = nil
        tableView.isScrollEnabled = true
        contextMenuOverlay?.dismiss(animated: animated)
        contextMenuOverlay = nil
    }
}

extension TaskListViewController: TaskListDisplayLogic {
    func displayTasks(viewModel: TaskList.Load.ViewModel) {
        activityIndicator.stopAnimating()
        rows = viewModel.rows
        footerLabel.text = viewModel.footerText
        tableView.reloadData()
    }

    func displayError(viewModel: TaskList.ErrorState.ViewModel) {
        activityIndicator.stopAnimating()
        let alert = UIAlertController(title: "Ошибка", message: viewModel.message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension TaskListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rows.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: TaskTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? TaskTableViewCell else {
            return UITableViewCell()
        }
        let row = rows[indexPath.row]
        cell.configure(with: row)
        cell.onToggle = { [weak self] in
            self?.interactor?.toggleTaskCompletion(request: TaskList.ToggleComplete.Request(taskId: row.id))
        }
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        88
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        prepareEdit(taskId: rows[indexPath.row].id)
    }
}

extension TaskListViewController: TaskListContextMenuOverlayDelegate {
    func contextMenuOverlay(_ overlay: TaskListContextMenuOverlay, didSelect action: TaskContextAction) {
        guard let taskId = contextMenuTaskId else { return }
        dismissContextMenu()

        switch action {
        case .edit:
            prepareEdit(taskId: taskId)
        case .share:
            shareTask(taskId: taskId)
        case .delete:
            interactor?.deleteTask(request: TaskList.Delete.Request(taskId: taskId))
        }
    }

    func contextMenuOverlayDidDismiss(_ overlay: TaskListContextMenuOverlay) {
        contextMenuCell?.isHidden = false
        contextMenuCell = nil
        contextMenuTaskId = nil
        tableView.isScrollEnabled = true
        contextMenuOverlay = nil
    }
}

extension TaskListViewController: TaskSearchBarViewDelegate {
    func taskSearchBar(_ searchBar: TaskSearchBarView, textDidChange text: String) {
        interactor?.searchTasks(request: TaskList.Search.Request(query: text))
    }

    func taskSearchBarDidTapMicrophone(_ searchBar: TaskSearchBarView) {
        // Placeholder for voice input — reserved for future enhancement.
    }
}
