//
//  SettingsView.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import SwiftUI

struct SettingsView: View {
    let viewModel: CompanyListViewModel

    var body: some View {
        Form {
            Section("Sort order") {
                Picker("Sort by", selection: Binding(
                    get: { viewModel.sortOrder },
                    set: { viewModel.sortOrder = $0 }
                )) {
                    Text("Name A-Z").tag(SortOrder.name)
                    Text("Market cap ↑").tag(SortOrder.marketCapAsc)
                    Text("Market cap ↓").tag(SortOrder.marketCapDesc)
                }
                .pickerStyle(.segmented)
            }
            
            Section("Favorites") {
                Toggle("Favorites only", isOn: Binding(
                    get: { viewModel.showFavoritesOnly },
                    set: { viewModel.showFavoritesOnly = $0 }
                ))
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}
