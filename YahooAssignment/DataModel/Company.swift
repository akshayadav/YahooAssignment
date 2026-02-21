//
//  Company.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import Foundation

struct MarketCap: Codable, Equatable, Hashable {
    let fmt: String
    let longFmt: String
    let raw: Double

    enum CodingKeys: String, CodingKey {
        case fmt
        case longFmt
        case raw
    }
}

struct Company: Codable, Identifiable, Equatable, Hashable {
    let symbol: String
    let name: String
    let marketCap: MarketCap

    // Use symbol as the stable identifier, mentioned in assignment
    var id: String { symbol }

    enum CodingKeys: String, CodingKey {
        case symbol
        case name
        case marketCap
    }
}

