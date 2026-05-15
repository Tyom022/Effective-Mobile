//
//  TaskTableViewCell.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

final class TaskTableViewCell: UITableViewCell {
    static let reuseIdentifier = "TaskTableViewCell"

    private let statusButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let dateLabel = UILabel()
    private let separator = UIView()
    var onToggle: (() -> Void)?
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let horizontalPadding: CGFloat = 20
        let statusSize: CGFloat = 28

        statusButton.pin
            .left(horizontalPadding)
            .top(16)
            .width(statusSize)
            .height(statusSize)
            .layout()

        let textLeft = statusButton.frame.maxX + 14
        titleLabel.pin
            .left(textLeft)
            .right(horizontalPadding)
            .top(14)
            .height(22)
            .layout()

        descriptionLabel.pin
            .below(titleLabel, spacing: 4)
            .left(textLeft)
            .right(horizontalPadding)
            .height(18)
            .layout()

        dateLabel.pin
            .below(descriptionLabel, spacing: 6)
            .left(textLeft)
            .right(horizontalPadding)
            .height(16)
            .layout()

        separator.pin
            .left(horizontalPadding)
            .right(horizontalPadding)
            .bottom(0)
            .height(1)
            .layout()
    }

    func configure(with viewModel: TaskList.TaskRowViewModel) {
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
        dateLabel.text = viewModel.dateText
        applyCompletionStyle(isCompleted: viewModel.isCompleted)
        updateStatusIcon(isCompleted: viewModel.isCompleted)
    }

    private func setup() {
        backgroundColor = .clear
        selectionStyle = .none

        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = AppColors.primaryText
        titleLabel.numberOfLines = 1

        descriptionLabel.font = .systemFont(ofSize: 14, weight: .regular)
        descriptionLabel.textColor = AppColors.primaryText
        descriptionLabel.numberOfLines = 1

        dateLabel.font = .systemFont(ofSize: 12, weight: .regular)
        dateLabel.textColor = AppColors.secondaryText

        separator.backgroundColor = AppColors.separator

        statusButton.addTarget(self, action: #selector(toggleTapped), for: .touchUpInside)

        contentView.addSubview(statusButton)
        contentView.addSubview(titleLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(dateLabel)
        contentView.addSubview(separator)
    }

    private func applyCompletionStyle(isCompleted: Bool) {
        let attributes: [NSAttributedString.Key: Any] = [
            .strikethroughStyle: isCompleted ? NSUnderlineStyle.single.rawValue : 0,
            .foregroundColor: isCompleted ? AppColors.secondaryText : AppColors.primaryText
        ]
        titleLabel.attributedText = NSAttributedString(string: titleLabel.text ?? "", attributes: attributes)

        let descriptionAttributes: [NSAttributedString.Key: Any] = [
            .strikethroughStyle: isCompleted ? NSUnderlineStyle.single.rawValue : 0,
            .foregroundColor: isCompleted ? AppColors.secondaryText : AppColors.primaryText
        ]
        descriptionLabel.attributedText = NSAttributedString(
            string: descriptionLabel.text ?? "",
            attributes: descriptionAttributes
        )
    }

    private func updateStatusIcon(isCompleted: Bool) {
        let imageName = isCompleted ? "checkmark.circle.fill" : "circle"
        let color = isCompleted ? AppColors.accent : AppColors.secondaryText
        let image = UIImage(systemName: imageName)?.withRenderingMode(.alwaysTemplate)
        statusButton.setImage(image, for: .normal)
        statusButton.tintColor = color
    }

    @objc private func toggleTapped() {
        onToggle?()
    }
}
