//
//  TaskListContextMenuOverlay.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

protocol TaskListContextMenuOverlayDelegate: AnyObject {
    func contextMenuOverlay(_ overlay: TaskListContextMenuOverlay, didSelect action: TaskContextAction)
    func contextMenuOverlayDidDismiss(_ overlay: TaskListContextMenuOverlay)
}

final class TaskListContextMenuOverlay: UIView {
    weak var delegate: TaskListContextMenuOverlayDelegate?

    private let snapshotImageView = UIImageView()
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private let dimView = UIView()
    private let previewView = TaskContextPreviewView()
    private let menuView = TaskContextActionMenuView()

    private var previewFrame: CGRect = .zero
    private var previewContentWidth: CGFloat = 0
    private var menuContentWidth: CGFloat = 0
    private let previewHeight: CGFloat = 128
    private let menuHeight: CGFloat = 144
    private let menuSpacing: CGFloat = 15
    private let previewHorizontalInset: CGFloat = 20
    private let menuHorizontalInset: CGFloat = 53

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func present(from sourceFrame: CGRect, viewModel: TaskList.TaskRowViewModel, in container: UIView, sourceCell: UITableViewCell?) {
        frame = container.bounds
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(self)

        captureSnapshot(from: container)
        sourceCell?.isHidden = true

        previewContentWidth = container.bounds.width - previewHorizontalInset * 2
        menuContentWidth = container.bounds.width - menuHorizontalInset * 2
        var previewY = sourceFrame.minY
        let totalHeight = previewHeight + menuSpacing + menuHeight
        let maxY = bounds.height - totalHeight - 24
        if previewY > maxY {
            previewY = max(24, maxY)
        }

        previewFrame = CGRect(x: previewHorizontalInset, y: previewY, width: previewContentWidth, height: previewHeight)

        previewView.configure(with: viewModel)
        layoutContent()

        alpha = 0
        previewView.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
        menuView.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)

        UIView.animate(withDuration: 0.28, delay: 0, options: .curveEaseOut) {
            self.alpha = 1
            self.previewView.transform = .identity
            self.menuView.transform = .identity
        }
    }

    func dismiss(animated: Bool = true, completion: (() -> Void)? = nil) {
        let animations = {
            self.alpha = 0
            self.previewView.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
            self.menuView.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
        }
        let cleanup = {
            self.removeFromSuperview()
            completion?()
            self.delegate?.contextMenuOverlayDidDismiss(self)
        }

        if animated {
            UIView.animate(withDuration: 0.2, animations: animations) { _ in cleanup() }
        } else {
            animations()
            cleanup()
        }
    }

    private func setup() {
        snapshotImageView.contentMode = .scaleAspectFill
        snapshotImageView.clipsToBounds = true

        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.45)

        menuView.delegate = self

        let tap = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        dimView.addGestureRecognizer(tap)
        dimView.isUserInteractionEnabled = true

        addSubview(snapshotImageView)
        addSubview(blurView)
        addSubview(dimView)
        addSubview(previewView)
        addSubview(menuView)
    }

    private func captureSnapshot(from container: UIView) {
        let renderer = UIGraphicsImageRenderer(bounds: container.bounds)
        let image = renderer.image { _ in
            container.drawHierarchy(in: container.bounds, afterScreenUpdates: false)
        }
        snapshotImageView.image = image
    }

    private func layoutContent() {
        snapshotImageView.frame = bounds
        blurView.frame = bounds
        dimView.frame = bounds

        previewView.frame = previewFrame

        let menuY = previewFrame.maxY + menuSpacing
        menuView.frame = CGRect(x: menuHorizontalInset, y: menuY, width: menuContentWidth, height: menuHeight)
    }

    @objc private func backgroundTapped() {
        dismiss()
    }
}

extension TaskListContextMenuOverlay: TaskContextActionMenuViewDelegate {
    func taskContextActionMenu(_ menu: TaskContextActionMenuView, didSelect action: TaskContextAction) {
        delegate?.contextMenuOverlay(self, didSelect: action)
    }
}
