//
//  TaskContextActionMenuView.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//
import UIKit

enum TaskContextAction {
    case edit
    case share
    case delete
}

protocol TaskContextActionMenuViewDelegate: AnyObject {
    func taskContextActionMenu(_ menu: TaskContextActionMenuView, didSelect action: TaskContextAction)
}

final class TaskContextActionMenuView: UIView {
    weak var delegate: TaskContextActionMenuViewDelegate?

    private let editRow = TaskContextMenuRowView()
    private let shareRow = TaskContextMenuRowView()
    private let deleteRow = TaskContextMenuRowView()

    private let rowHeight: CGFloat = 48

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        editRow.pin
            .top(0)
            .left(0)
            .right(0)
            .height(rowHeight)
            .layout()

        shareRow.pin
            .below(editRow)
            .left(0)
            .right(0)
            .height(rowHeight)
            .layout()

        deleteRow.pin
            .below(shareRow)
            .left(0)
            .right(0)
            .height(rowHeight)
            .layout()
    }

    private func setup() {
        backgroundColor = .white
        layer.cornerRadius = 14
        clipsToBounds = true

        let rowTintColor = UIColor.black
        editRow.configure(
            title: "Редактировать",
            iconName: "square.and.pencil",
            tintColor: rowTintColor
        )
        shareRow.configure(
            title: "Поделиться",
            iconName: "square.and.arrow.up",
            tintColor: rowTintColor
        )
        deleteRow.configure(
            title: "Удалить",
            iconName: "trash",
            tintColor: AppColors.destructive
        )

        editRow.setShowsSeparator(true)
        shareRow.setShowsSeparator(true)
        deleteRow.setShowsSeparator(false)

        editRow.addTarget(self, action: #selector(editTapped), for: .touchUpInside)
        shareRow.addTarget(self, action: #selector(shareTapped), for: .touchUpInside)
        deleteRow.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)

        addSubview(editRow)
        addSubview(shareRow)
        addSubview(deleteRow)
    }

    @objc private func editTapped() {
        delegate?.taskContextActionMenu(self, didSelect: .edit)
    }

    @objc private func shareTapped() {
        delegate?.taskContextActionMenu(self, didSelect: .share)
    }

    @objc private func deleteTapped() {
        delegate?.taskContextActionMenu(self, didSelect: .delete)
    }
}

private final class TaskContextMenuRowView: UIControl {
    private let titleLabel = UILabel()
    private let iconView = UIImageView()
    private let separator = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(title: String, iconName: String, tintColor: UIColor) {
        titleLabel.text = title
        titleLabel.textColor = tintColor
        iconView.image = UIImage(systemName: iconName)?.withRenderingMode(.alwaysTemplate)
        iconView.tintColor = tintColor
    }

    func setShowsSeparator(_ shows: Bool) {
        separator.isHidden = !shows
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let horizontalPadding: CGFloat = 16

        titleLabel.pin
            .left(horizontalPadding)
            .top(0)
            .height(bounds.height)
            .width(200)
            .layout()

        iconView.pin
            .right(horizontalPadding)
            .width(22)
            .height(22)
            .layout()
        iconView.center.y = bounds.midY

        separator.pin
            .left(horizontalPadding)
            .right(horizontalPadding)
            .bottom(0)
            .height(0.5)
            .layout()
    }

    private func setup() {
        backgroundColor = .clear

        titleLabel.font = .systemFont(ofSize: 17, weight: .regular)

        iconView.contentMode = .scaleAspectFit

        separator.backgroundColor = UIColor(white: 0.85, alpha: 1)

        addSubview(titleLabel)
        addSubview(iconView)
        addSubview(separator)
    }
}
