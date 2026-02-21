//
//  CompanyListViewer.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import SwiftUI

struct CompanyListViewer: View {
    
    @Bindable
    var viewModel = CompanyListViewModel()
    
    var body: some View {
        CompanyListView(viewModel: viewModel)
    }
}

struct CompanyListView: View {
    let viewModel: CompanyListViewModel
    @State private var didTriggerInitialLoad = false

    var body: some View {
        NavigationStack {
            
            
            List(viewModel.displayedCompanies) { company in
                NavigationLink {
                    CompanyDetailView(viewModel: viewModel, company: company)
                } label: {
                    CompanyRow(
                        company: company,
                        isFavorite: viewModel.isFavorite(company),
                        onToggleFavorite: { viewModel.toggleFavorite(company) }
                    )
                }
                .onAppear {
                    viewModel.loadNextPageIfNeeded(currentItem: company)
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 2) {
                        Text("Companies")
                            .font(.headline)
                        
                        Text(lastUpdatedText)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .frame(height: 16, alignment: .center)
                    }
                    .frame(maxWidth: .infinity)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink {
                        SettingsView(viewModel: viewModel)
                    } label: {
                        Image(systemName: "gear")
                    }
                }
            }


            .searchable(text: Binding(  // Manual binding to the Search Text
                get: { viewModel.searchText },
                set: { viewModel.searchText = $0 }
            ))
            .refreshable {
                await viewModel.reloadFromStart()
            }
            .onAppear {
                guard !didTriggerInitialLoad else { return }
                didTriggerInitialLoad = true
                Task { await viewModel.loadFirstPageIfNeeded() }
            }
            .alert("Error", isPresented: .constant(viewModel.error != nil)) {
                Button("Retry") {
                    Task { await viewModel.reloadFromStart() }
                }
                Button("Dismiss", role: .cancel) {
                    viewModel.clearError()
                }
            } message: {
                Text(viewModel.error?.localizedDescription ?? "Unknown error")
            }

        }
    }
    
    private var lastUpdatedText: String {
        if let lastUpdated = viewModel.lastUpdated {
            let formatter = DateFormatter()
            formatter.dateFormat = "hh:mm:ss"
            return "Last Updated on: \(formatter.string(from: lastUpdated))"
        } else {
            return ""  // Empty string, same height as formatted text
        }
    }

}
