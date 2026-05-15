//
//  Pinable.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import UIKit

protocol Pinable: AnyObject {
    var frame: CGRect { get set }
    var bounds: CGRect { get }
    var superview: UIView? { get }
}

extension UIView: Pinable {}
