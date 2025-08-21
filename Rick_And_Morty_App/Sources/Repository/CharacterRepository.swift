//
//  CharacterRepository.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//

// CharacterRepository.swift
import Foundation

protocol CharacterRepository {
    func page(query: CharacterQuery) async throws -> PagedResponse<CharacterRM>
    func detail(id: Int) async throws -> CharacterRM
    func episodes(ids: [Int]) async throws -> [EpisodeRM]
}

struct CharacterRepositoryLive: CharacterRepository {
    func page(query: CharacterQuery) async throws -> PagedResponse<CharacterRM> {
        try await RickAndMortyAPI.shared.fetchCharacters(query: query)
    }
    func detail(id: Int) async throws -> CharacterRM {
        try await RickAndMortyAPI.shared.fetchCharacter(id: id)
    }
    func episodes(ids: [Int]) async throws -> [EpisodeRM] {
        try await RickAndMortyAPI.shared.fetchEpisodes(ids: ids)
    }
}
