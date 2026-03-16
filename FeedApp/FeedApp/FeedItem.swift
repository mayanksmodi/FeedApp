//
//  FeedItem.swift
//  FeedApp
//
//  Created by Mayank on 2/4/26.
//

import SwiftUI
import Combine

// MARK: - Model
struct FeedItem: Identifiable, Equatable {
    let id: UUID = UUID()
    let title: String
    let subtitle: String
}

