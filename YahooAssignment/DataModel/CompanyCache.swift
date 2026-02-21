//
//  CompanyCache.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import Foundation

final class CompanyCache {
    private let cacheURL: URL = {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        return dir.appendingPathComponent("companies.json")
    }()

    func load() -> [Company] {
        guard let data = try? Data(contentsOf: cacheURL) else { return [] }
        return (try? JSONDecoder().decode([Company].self, from: data)) ?? []
    }

    func save(_ companies: [Company]) {
        guard let data = try? JSONEncoder().encode(companies) else { return }
        try? data.write(to: cacheURL, options: .atomic)
    }
}

final class SettingsStore {
    private let key = "UserSettings"

    func load() -> UserSettings {
        guard let data = UserDefaults.standard.data(forKey: key),
              let settings = try? JSONDecoder().decode(UserSettings.self, from: data) else {
            return UserSettings(sortOrder: .name, favoriteSymbols: [])
        }
        return settings
    }

    func save(_ settings: UserSettings) {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
