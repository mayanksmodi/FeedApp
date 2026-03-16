//
//  FeedService.swift
//  FeedApp
//
//  Created by Mayank on 2/4/26.
//

import SwiftUI
import Combine

// MARK: - Mock API Service
actor FeedService {
    private let pageSize = 10
    private let maxPage = 5

    func fetchFeed(page: Int) async throws -> [FeedItem] {
        try await Task.sleep(nanoseconds: 800_000_000) // 800 ms delay
        
        // Stop pagination
        if page > maxPage {
            return []
        }
        
        // Random failure on page 2 or 3
        if page == 2 || page == 3 {
            if Bool.random() {
                throw URLError(.badServerResponse)
            }
        }
        
        return (1...pageSize).map {
            FeedItem(
                title: "Item \($0 + (page - 1) * pageSize)",
                subtitle: "This is a description for item \($0)"
            )
        }
    }
}

