//
//  TaskDateFormatter.swift
//  Effective Mobile
//
//  Created by Artyom Arzumanyan on 15.05.26.
//

import Foundation

enum TaskDateFormatter {
    private static let displayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yy"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()

    static func displayString(from date: Date) -> String {
        displayFormatter.string(from: date)
    }
}
