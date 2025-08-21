//
//  LocationDetailViewModel.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


import Foundation
import Observation

@MainActor
final class LocationDetailViewModel: ObservableObject {
    @Published private(set) var location: LocationRM?
    @Published private(set) var residents: [CharacterRM] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let id: Int
    init(id: Int) { self.id = id }
    
    func load() async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do {
            // Lokasyon detayını çek
            let loc = try await RickAndMortyAPI.shared.fetchLocation(id: id)
            self.location = loc
            
            // Resident karakter ID’lerini çıkar
            let ids = loc.residents
                .compactMap { URL(string: $0)?.lastPathComponent }
                .compactMap(Int.init)
            guard !ids.isEmpty else { self.residents = []; return }
            
            // Karakterleri toplu çek
            self.residents = try await RickAndMortyAPI.shared.fetchCharacters(ids: ids)
                .sorted { $0.name < $1.name }
        } catch {
            self.errorMessage = (error as? APIError)?.localizedDescription ?? error.localizedDescription
        }
    }
}