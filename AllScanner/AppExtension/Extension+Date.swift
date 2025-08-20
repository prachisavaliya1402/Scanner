//
//  Extension+Date.swift
//  AllScanner
//
//  Created by prachi on 09/08/23.
//

import Foundation

extension Date {
    static func getFormattedDate(date: Date, format: String) -> String {
        let dateformat = DateFormatter()
        dateformat.dateFormat = format
        return dateformat.string(from: date)
    }
}
