//
//  DataManager.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import Foundation
import Observation


@Observable
final class DataManager {
    static let shared = DataManager()
    
    private init() {
        startAutoRefresh()
        loadCachedData()
    }
    
    var companies: [Company] = []
    var lastUpdated: Date?
    var isRefreshing = false
    var error: Error? = nil
    
    let cache = CompanyCache()
    
    private let networkService = NetworkService.shared
    private var refreshTimer: Timer?
    
    func refreshData() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        error = nil  // Clear previous errors
        
        do {
            let newCompanies = try await networkService.fetchCompanies(page: 1)
            await MainActor.run {
                self.companies = newCompanies
                self.cache.save(newCompanies)
                self.lastUpdated = Date()
                self.isRefreshing = false
                self.error = nil
            }
        } catch {
            await MainActor.run {
                self.isRefreshing = false
                self.error = error  // Set error to show in UI if needed
            }
        }
    }
    
    private func loadCachedData() {
        companies = cache.load()
    }
    
    private func startAutoRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task {
                await self?.refreshData()
            }
        }
    }
}

