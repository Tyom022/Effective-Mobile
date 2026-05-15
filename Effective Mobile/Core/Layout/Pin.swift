//
//  Pin.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

final class Pin {
    private weak var view: UIView?
    private var topInset: CGFloat?
    private var leftInset: CGFloat?
    private var rightInset: CGFloat?
    private var bottomInset: CGFloat?
    private var fixedWidth: CGFloat?
    private var fixedHeight: CGFloat?
    private var belowView: UIView?
    private var belowSpacing: CGFloat = 0
    private var rightOfView: UIView?
    private var rightSpacing: CGFloat = 0

    init(view: UIView) {
        self.view = view
    }

    @discardableResult
    func top(_ value: CGFloat) -> Pin {
        topInset = value
        return self
    }

    @discardableResult
    func left(_ value: CGFloat) -> Pin {
        leftInset = value
        return self
    }

    @discardableResult
    func right(_ value: CGFloat) -> Pin {
        rightInset = value
        return self
    }

    @discardableResult
    func bottom(_ value: CGFloat) -> Pin {
        bottomInset = value
        return self
    }

    @discardableResult
    func width(_ value: CGFloat) -> Pin {
        fixedWidth = value
        return self
    }

    @discardableResult
    func height(_ value: CGFloat) -> Pin {
        fixedHeight = value
        return self
    }

    @discardableResult
    func below(_ anchor: UIView, spacing: CGFloat = 0) -> Pin {
        belowView = anchor
        belowSpacing = spacing
        return self
    }

    @discardableResult
    func right(of anchor: UIView, spacing: CGFloat = 0) -> Pin {
        rightOfView = anchor
        rightSpacing = spacing
        return self
    }

    func layout() {
        guard let view, let superview = view.superview else { return }

        let container = superview.bounds
        var frame = view.frame

        if let belowView {
            frame.origin.y = belowView.frame.maxY + belowSpacing
        } else if let topInset {
            frame.origin.y = topInset
        }

        if let rightOfView {
            frame.origin.x = rightOfView.frame.maxX + rightSpacing
        } else if let leftInset {
            frame.origin.x = leftInset
        }

        if let fixedWidth {
            frame.size.width = fixedWidth
        } else if let leftInset, let rightInset {
            frame.size.width = container.width - leftInset - rightInset
        }

        if let rightInset, leftInset == nil, rightOfView == nil {
            if fixedWidth != nil {
                frame.origin.x = container.width - frame.size.width - rightInset
            } else if fixedWidth == nil {
                frame.size.width = container.width - frame.origin.x - rightInset
            }
        }

        if let fixedHeight {
            frame.size.height = fixedHeight
        } else if let topInset, let bottomInset {
            frame.size.height = container.height - topInset - bottomInset
        }

        if let bottomInset, topInset == nil, belowView == nil, fixedHeight != nil {
            frame.origin.y = container.height - frame.size.height - bottomInset
        }

        if let bottomInset, fixedHeight == nil, topInset != nil || belowView != nil {
            let top = frame.origin.y
            frame.size.height = container.height - top - bottomInset
        }

        view.frame = frame
    }
}

extension UIView {
    var pin: Pin {
        Pin(view: self)
    }
}
