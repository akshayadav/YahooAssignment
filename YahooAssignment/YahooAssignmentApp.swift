//
//  YahooAssignmentApp.swift
//  YahooAssignment
//
//  Created by Akshay Yadav on 2/21/26.
//

import SwiftUI
import SwiftData

@main
struct YahooAssignmentApp: App {
    @State private var viewModel = CompanyListViewModel()
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            CompanyListView(viewModel: viewModel)
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                    Task {
                        await DataManager.shared.refreshData()
                    }
                }
        }
    }
}
