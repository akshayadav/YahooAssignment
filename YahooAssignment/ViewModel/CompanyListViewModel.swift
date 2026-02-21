//
//  CompanyListViewModel.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import Foundation
import Observation

@Observable
final class CompanyListViewModel {
    
    // Settings state
    var sortOrder: SortOrder = .name
    var searchText: String = ""
    var showFavoritesOnly = false
    var favorites: Set<String> = []
    
    // Pagination
    private var currentPage = 1
    private let pageSize = 50
    var hasMorePages = true
    
    var error: Error? = nil
    
    // Reference shared data manager
    private let dataManager = DataManager.shared
    
    var companies: [Company] {
        dataManager.companies
    }
    
    var isLoadingPage: Bool {
        dataManager.isRefreshing
    }
    
    var lastUpdated: Date? {
        dataManager.lastUpdated
    }
    
    private let settingsStore = SettingsStore()
    
    init() {
        let settings = settingsStore.load()
        sortOrder = settings.sortOrder
        favorites = settings.favoriteSymbols
    }
    
    var displayedCompanies: [Company] {
        var filtered = companies

        if !searchText.isEmpty {
            let lower = searchText.lowercased()
            filtered = filtered.filter {
                $0.name.lowercased().contains(lower) ||
                $0.symbol.lowercased().contains(lower)
            }
        }
        
        if showFavoritesOnly {
            filtered = filtered.filter { isFavorite($0) }
        }

        switch sortOrder {
        case .name:
            filtered.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .marketCapAsc:
            filtered.sort { $0.marketCap.raw < $1.marketCap.raw }
        case .marketCapDesc:
            filtered.sort { $0.marketCap.raw > $1.marketCap.raw }
        }

        return filtered
    }
    

    
    func loadNextPageIfNeeded(currentItem: Company?) {
        guard !dataManager.isRefreshing, hasMorePages, !companies.isEmpty else { return }
        
        if let item = currentItem,
           let index = companies.firstIndex(where: { $0.symbol == item.symbol }),
           index >= companies.count - 10 {
            Task { await loadNextPage(force: false) }
        }
    }
    
    @MainActor
    private func loadNextPage(force: Bool) async {
        guard !dataManager.isRefreshing, hasMorePages || force else { return }
        
        do {
            let newCompanies = try await NetworkService.shared.fetchCompanies(
                page: currentPage,
                pageSize: pageSize
            )
            
            if !newCompanies.isEmpty {
                dataManager.companies = newCompanies
                DataManager.shared.cache.save(newCompanies)
            }
            
            hasMorePages = newCompanies.count == pageSize
            if hasMorePages {
                currentPage += 1
            }
            
        } catch {
            hasMorePages = false
        }
    }
    
    @MainActor
    func reloadFromStart() async {
        await dataManager.refreshData()
        error = dataManager.error  // ← Direct assignment
    }
    
    @MainActor
    func loadFirstPageIfNeeded() async {
        guard !dataManager.isRefreshing, companies.isEmpty else { return }
        currentPage = 1
        hasMorePages = true
        await dataManager.refreshData()
        error = dataManager.error
    }
    
    func clearError() {
        error = nil
    }

    
    func toggleFavorite(_ company: Company) {
        if favorites.contains(company.symbol) {
            favorites.remove(company.symbol)
        } else {
            favorites.insert(company.symbol)
        }
        saveSettings()
    }
    
    func isFavorite(_ company: Company) -> Bool {
        favorites.contains(company.symbol)
    }
    
    func updateSortOrder(_ order: SortOrder) {
        sortOrder = order
        saveSettings()
    }
    
    private func saveSettings() {
        let settings = UserSettings(sortOrder: sortOrder,
                                    favoriteSymbols: favorites)
        settingsStore.save(settings)
    }
}
