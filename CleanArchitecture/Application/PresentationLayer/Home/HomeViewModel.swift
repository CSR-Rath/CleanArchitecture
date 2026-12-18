//
//  HomeViewModel.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    
    @Published private(set) var items: [FeedItem] = []
    @Published private(set) var state: UIState = .idle

    private let getFeedUseCase: GetFeedUseCaseProtocol

    init(getFeedUseCase: GetFeedUseCaseProtocol) {
        self.getFeedUseCase = getFeedUseCase
    }

    func loadFeed() async {
        guard state != .loading else { return }
        state = .loading

        do {
            items = try await getFeedUseCase.execute()
            state = .idle
        } catch {
            state = .failed(error)
        }
    }
}
