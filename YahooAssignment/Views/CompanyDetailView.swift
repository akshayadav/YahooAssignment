//
//  CompanyDetailView.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import SwiftUI

struct CompanyDetailView: View {
    let viewModel: CompanyListViewModel
    let company: Company

    var body: some View {
        Form {
            Section(header: Text("Overview")) {
                HStack {
                    Text("Name")
                    Spacer()
                    Text(company.name)
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Symbol")
                    Spacer()
                    Text(company.symbol)
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Market Cap")
                    Spacer()
                    Text(company.marketCap.fmt)
                        .foregroundColor(.secondary)
                }
            }

            Section {
                Button {
                    viewModel.toggleFavorite(company)
                } label: {
                    Label(
                        viewModel.isFavorite(company) ? "Remove from Favorites" : "Add to Favorites",
                        systemImage: viewModel.isFavorite(company) ? "star.slash" : "star"
                    )
                }
            }
        }
        .navigationTitle(company.name)
    }
}

