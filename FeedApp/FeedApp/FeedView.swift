//
//  FeedView.swift
//  FeedApp
//
//  Created by Mayank on 2/4/26.
//

import SwiftUI
import Combine

// MARK: - View
struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()

    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isInitialLoading {
                    ProgressView("Loading...")
                } else if let error = viewModel.errorMessage {
                    ErrorView(message: error) {
                        viewModel.loadInitial()
                    }
                } else if viewModel.isEmpty {
                    Text("No data available")
                        .foregroundColor(.gray)
                } else {
                    listView
                }
            }
            .navigationTitle("Feed")
        }
        .onAppear {
            viewModel.loadInitial()
        }
    }
    
    private var listView: some View {
        List {
            ForEach(Array(viewModel.items.enumerated()), id: \.1.id) { index, item in
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.headline)
                    Text(item.subtitle)
                        .font(.subheadline)
                        .foregroundColor(colorForIndex(index))
                }
                .onAppear {
                    viewModel.loadMoreIfNeeded(currentItem: item)
                }
            }
            
            if viewModel.isPaginating {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
            }
        }
        .refreshable {
            viewModel.refresh()
        }
    }
    
    private func colorForIndex(_ i: Int) -> Color {
        let r = Double((37 &* i) % 255) / 255.0
        let g = Double((83 &* i &+ 50) % 255) / 255.0
        let b = Double((149 &* i &+ 100) % 255) / 255.0
        return Color(red: r, green: g, blue: b)
    }
}

// MARK: - Error View
struct ErrorView: View {
    let message: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Text(message)
                .foregroundColor(.red)
            Button("Retry", action: retryAction)
        }
    }
}

// MARK: - Preview
#Preview {
    FeedView()
}
