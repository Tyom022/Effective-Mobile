//
//  TaskSearchBarView.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

protocol TaskSearchBarViewDelegate: AnyObject {
    func taskSearchBar(_ searchBar: TaskSearchBarView, textDidChange text: String)
    func taskSearchBarDidTapMicrophone(_ searchBar: TaskSearchBarView)
}

final class TaskSearchBarView: UIView {
    weak var delegate: TaskSearchBarViewDelegate?

    private let fieldContainer = UIView()
    private let searchIconView = UIImageView()
    private let textField = UITextField()
    private let microphoneButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        fieldContainer.pin
            .top(0)
            .left(0)
            .right(0)
            .height(36)
            .layout()

        searchIconView.pin
            .left(12)
            .width(18)
            .height(18)
            .layout()
        searchIconView.center.y = fieldContainer.bounds.midY

        microphoneButton.pin
            .right(10)
            .width(24)
            .height(24)
            .layout()
        microphoneButton.center.y = fieldContainer.bounds.midY

        let textLeft = searchIconView.frame.maxX + 8
        let textWidth = microphoneButton.frame.minX - textLeft - 4
        textField.pin
            .left(textLeft)
            .top(0)
            .width(max(textWidth, 0))
            .height(36)
            .layout()
    }

    private func setup() {
        backgroundColor = .clear

        fieldContainer.backgroundColor = AppColors.searchFieldBackground
        fieldContainer.layer.cornerRadius = 10
        fieldContainer.clipsToBounds = true

        let searchImage = UIImage(systemName: "magnifyingglass")?
            .withConfiguration(UIImage.SymbolConfiguration(pointSize: 15, weight: .medium))
        searchIconView.image = searchImage
        searchIconView.tintColor = AppColors.searchPlaceholder
        searchIconView.contentMode = .scaleAspectFit

        textField.delegate = self
        textField.font = .systemFont(ofSize: 17, weight: .regular)
        textField.textColor = AppColors.primaryText
        textField.tintColor = AppColors.accent
        textField.returnKeyType = .search
        textField.autocorrectionType = .no
        textField.autocapitalizationType = .none
        textField.attributedPlaceholder = NSAttributedString(
            string: "Search",
            attributes: [
                .foregroundColor: AppColors.searchPlaceholder,
                .font: UIFont.systemFont(ofSize: 17, weight: .regular)
            ]
        )
        textField.addTarget(self, action: #selector(textDidChange), for: .editingChanged)

        let micImage = UIImage(systemName: "mic")?
            .withConfiguration(UIImage.SymbolConfiguration(pointSize: 17, weight: .regular))
        microphoneButton.setImage(micImage, for: .normal)
        microphoneButton.tintColor = AppColors.searchPlaceholder
        microphoneButton.contentHorizontalAlignment = .center
        microphoneButton.contentVerticalAlignment = .center
        microphoneButton.addTarget(self, action: #selector(microphoneTapped), for: .touchUpInside)

        addSubview(fieldContainer)
        fieldContainer.addSubview(searchIconView)
        fieldContainer.addSubview(textField)
        fieldContainer.addSubview(microphoneButton)
    }

    @objc private func textDidChange() {
        delegate?.taskSearchBar(self, textDidChange: textField.text ?? "")
    }

    @objc private func microphoneTapped() {
        delegate?.taskSearchBarDidTapMicrophone(self)
    }
}

extension TaskSearchBarView: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
