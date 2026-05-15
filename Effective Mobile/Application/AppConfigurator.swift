//
//  AppConfigurator.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//


import UIKit

enum AppConfigurator {
    static func configureAppearance() {
        UIView.appearance().tintColor = AppColors.accent
        UINavigationBar.appearance().tintColor = AppColors.accent
    }
}
