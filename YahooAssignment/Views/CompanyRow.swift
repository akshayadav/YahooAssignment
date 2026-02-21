//
//  CompanyRow.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import SwiftUI

struct CompanyRow: View {
    let company: Company
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 40, height: 40)
                .overlay(
                    Text(String(company.symbol.prefix(1)))
                        .font(.headline)
                        .foregroundColor(.primary)
                )

            VStack(alignment: .leading) {
                Text(company.name)
                    .font(.headline)
                Text(company.symbol)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(company.marketCap.fmt)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button(action: onToggleFavorite) {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .foregroundColor(isFavorite ? .yellow : .gray)
            }
            .buttonStyle(.plain)
        }
    }
}

