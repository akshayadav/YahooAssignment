//
//  NetworkService.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import Foundation

enum NetworkServiceComponent: String, CaseIterable {
    case baseURL = "https://us-central1-fbconfig-90755.cloudfunctions.net/getAllCompanies"
}

enum NetworkServiceError: Error {
    case invalidURL(String)
    case invalidURLComponents
    case badResponse(Int)
    case decodingError
}

final class NetworkService {

    // MARK: - Singleton

    static let shared = NetworkService()
    private init() { }

    // MARK: - Properties

    
    private let session: URLSession = .shared

    // MARK: - Public API

    /// Loads a single page of companies.
    /// - Parameters:
    ///   - page: 1-based page index (1, 2, 3, ...)
    ///   - pageSize: number of items per page
    func fetchCompanies(page: Int,
                        pageSize: Int = 50) async throws -> [Company] {
        
        guard let baseURL = URL(string: NetworkServiceComponent.baseURL.rawValue) else {
            throw NetworkServiceError.invalidURL("Unable to create URL from \(NetworkServiceComponent.baseURL.rawValue)")
        }

        guard let  baseComponents = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw NetworkServiceError.invalidURLComponents
        }
        var components = baseComponents
        components.queryItems = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "pageSize", value: String(pageSize))
        ]

        guard let url = components.url else {
            throw NetworkServiceError.invalidURL("Unable to retrieve URL from URLComponents")
        }

        let (data, response) = try await session.data(from: url)

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {
            throw NetworkServiceError.badResponse(http.statusCode)
        }
        
        do {
            let companies = try JSONDecoder().decode([Company?].self, from: data)
            
//            print(String(data: data, encoding: .utf8))
            
            return companies.compactMap {$0}
        } catch {
            throw NetworkServiceError.decodingError
        }
    }
}
