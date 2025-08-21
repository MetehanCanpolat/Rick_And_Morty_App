//
//  CharacterDetailViewModel.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


import Foundation
import Observation

@MainActor
final class CharacterDetailViewModel: ObservableObject {
    @Published private(set) var character: CharacterRM?
    @Published private(set) var episodes: [EpisodeRM] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let repo: CharacterRepository
    private let id: Int
    
    init(id: Int, repo: CharacterRepository = CharacterRepositoryLive()) {
        self.id = id
        self.repo = repo
    }
    
    func load() async {
        isLoading = true; errorMessage = nil
        do {
            let ch = try await repo.detail(id: id)
            self.character = ch
            // Ep id’lerini çıkar
            let ids = ch.episode.compactMap { URL(string: $0)?.lastPathComponent }.compactMap(Int.init)
            if !ids.isEmpty {
                self.episodes = try await repo.episodes(ids: ids)
            } else {
                self.episodes = []
            }
        } catch {
            self.errorMessage = (error as? APIError)?.localizedDescription ?? error.localizedDescription
        }
        isLoading = false
    }
}
