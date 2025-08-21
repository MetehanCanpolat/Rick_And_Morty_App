//
//  EpisodesViewModel.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


// EpisodesViewModel.swift
import Foundation
import Observation

@MainActor
final class EpisodesViewModel: ObservableObject {
    @Published private(set) var items: [EpisodeRM] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var searchText: String = "" // name veya episode kodu (S01E01) için
    
    private var currentPage = 1
    private var totalPages = 1
    
    func refresh() async {
        currentPage = 1; totalPages = 1; items.removeAll()
        await loadMore(force: true)
    }
    
    func loadMore(force: Bool = false, currentItem item: EpisodeRM? = nil) async {
        guard !isLoading else { return }
        if !force, let item, let idx = items.firstIndex(of: item) {
            let threshold = max(items.count - 10, 0)
            guard idx >= threshold else { return }
        }
        guard currentPage <= totalPages else { return }
        
        isLoading = true; errorMessage = nil
        do {
            let page: PagedResponse<EpisodeRM> = try await RickAndMortyAPI.shared.fetchEpisodesPage(
                page: currentPage,
                name: searchText.isEmpty ? nil : searchText,
                code: nil // İstersen burada SxxExx koduna göre ara
            )
            if currentPage == 1 { items = page.results } else { items += page.results }
            totalPages = page.info.pages
            currentPage += 1
        } catch {
            errorMessage = (error as? APIError)?.localizedDescription ?? error.localizedDescription
        }
        isLoading = false
    }
}
