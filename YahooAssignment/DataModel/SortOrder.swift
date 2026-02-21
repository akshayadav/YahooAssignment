//
//  SortOrder.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

enum SortOrder: String, Codable, CaseIterable {
    case name
    case marketCapAsc 
    case marketCapDesc
}


struct UserSettings: Codable {
    var sortOrder: SortOrder
    var favoriteSymbols: Set<String>
}
