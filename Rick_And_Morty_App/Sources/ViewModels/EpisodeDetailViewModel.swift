//
//  EpisodeDetailViewModel.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


// EpisodeDetailViewModel.swift
import Foundation
import Observation

@MainActor
final class EpisodeDetailViewModel: ObservableObject {
    @Published private(set) var episode: EpisodeRM?
    @Published private(set) var characters: [CharacterRM] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let id: Int
    init(id: Int) { self.id = id }
    
    func load() async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do {
            let ep = try await RickAndMortyAPI.shared.fetchEpisode(id: id)
            self.episode = ep
            
            // Episode içindeki karakter ID’lerini çıkar
            let ids = ep.characters
                .compactMap { URL(string: $0)?.lastPathComponent }
                .compactMap(Int.init)
            guard !ids.isEmpty else {
                self.characters = []
                return
            }
            
            // Karakterleri toplu çek (API /character/1,2,3 destekliyor)
            self.characters = try await RickAndMortyAPI.shared.fetchCharacters(ids: ids)
                .sorted { $0.name < $1.name }
        } catch {
            self.errorMessage = (error as? APIError)?.localizedDescription ?? error.localizedDescription
        }
    }
}