//
//  TaskContextPreviewView.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

final class TaskContextPreviewView: UIView {
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let dateLabel = UILabel()

    private let horizontalPadding: CGFloat = 16

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        titleLabel.pin
            .left(horizontalPadding)
            .right(horizontalPadding)
            .top(18)
            .height(22)
            .layout()

        descriptionLabel.pin
            .below(titleLabel, spacing: 8)
            .left(horizontalPadding)
            .right(horizontalPadding)
            .height(44)
            .layout()

        dateLabel.pin
            .below(descriptionLabel, spacing: 10)
            .left(horizontalPadding)
            .right(horizontalPadding)
            .height(16)
            .layout()
    }

    func configure(with viewModel: TaskList.TaskRowViewModel) {
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
        dateLabel.text = viewModel.dateText
        applyCompletionStyle(isCompleted: viewModel.isCompleted)
    }

    private func setup() {
        backgroundColor = AppColors.cardBackground
        layer.cornerRadius = 14
        clipsToBounds = true

        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = AppColors.primaryText
        titleLabel.numberOfLines = 1

        descriptionLabel.font = .systemFont(ofSize: 14, weight: .regular)
        descriptionLabel.textColor = AppColors.primaryText
        descriptionLabel.numberOfLines = 2

        dateLabel.font = .systemFont(ofSize: 12, weight: .regular)
        dateLabel.textColor = AppColors.secondaryText

        addSubview(titleLabel)
        addSubview(descriptionLabel)
        addSubview(dateLabel)
    }

    private func applyCompletionStyle(isCompleted: Bool) {
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .strikethroughStyle: isCompleted ? NSUnderlineStyle.single.rawValue : 0,
            .foregroundColor: isCompleted ? AppColors.secondaryText : AppColors.primaryText
        ]
        titleLabel.attributedText = NSAttributedString(string: titleLabel.text ?? "", attributes: titleAttributes)

        let descriptionAttributes: [NSAttributedString.Key: Any] = [
            .strikethroughStyle: isCompleted ? NSUnderlineStyle.single.rawValue : 0,
            .foregroundColor: isCompleted ? AppColors.secondaryText : AppColors.primaryText
        ]
        descriptionLabel.attributedText = NSAttributedString(
            string: descriptionLabel.text ?? "",
            attributes: descriptionAttributes
        )
    }
}
