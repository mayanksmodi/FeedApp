//
//  FeedViewModel.swift
//  FeedApp
//
//  Created by Mayank on 2/4/26.
//

import SwiftUI
import Combine

// MARK: - ViewModel
@MainActor
final class FeedViewModel: ObservableObject {
    
    @Published private(set) var items: [FeedItem] = []
    @Published private(set) var isInitialLoading = false
    @Published private(set) var isPaginating = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var isEmpty = false
    
    private let service = FeedService()
    private var page = 1
    private var canLoadMore = true
    private var loadTask: Task<Void, Never>?
    
    // MARK: - Initial Load / Retry
    func loadInitial() {
        cancelOngoingTask()
        page = 1
        canLoadMore = true
        items = []
        isEmpty = false
        errorMessage = nil
        isInitialLoading = true
        
        loadTask = Task {
            await load(page: page, isRefresh: true)
        }
    }
    
    // MARK: - Pull to Refresh
    func refresh() {
        loadInitial()
    }
    
    // MARK: - Pagination
    func loadMoreIfNeeded(currentItem item: FeedItem) {
        guard canLoadMore,
              !isPaginating,
              item == items.last else { return }
        
        isPaginating = true
        page += 1
        
        loadTask = Task {
            await load(page: page, isRefresh: false)
        }
    }
    
    // MARK: - Core Loader
    private func load(page: Int, isRefresh: Bool) async {
        do {
            let newItems = try await service.fetchFeed(page: page)
            
            if newItems.isEmpty {
                canLoadMore = false
            }
            
            if isRefresh {
                items = newItems
            } else {
                items.append(contentsOf: newItems)
            }
            
            isEmpty = items.isEmpty
            errorMessage = nil
        } catch {
            if isRefresh {
                errorMessage = "Failed to load feed."
            } else {
                self.page -= 1 // rollback page on failure
            }
        }
        
        isInitialLoading = false
        isPaginating = false
    }
    
    private func cancelOngoingTask() {
        loadTask?.cancel()
        loadTask = nil
    }
}

