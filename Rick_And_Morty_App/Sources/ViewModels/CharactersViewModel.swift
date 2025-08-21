//
//  CharactersViewModel.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//

// CharactersViewModel.swift
import Foundation
import Observation

@MainActor
final class CharactersViewModel: ObservableObject {
    @Published private(set) var items: [CharacterRM] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var searchText: String = ""
    @Published var statusFilter: String = "" // alive/dead/unknown
    
    private var currentPage = 1
    private var totalPages = 1
    private let repo: CharacterRepository
    
    init(repo: CharacterRepository = CharacterRepositoryLive()) {
        self.repo = repo
    }
    
    func refresh() async {
        currentPage = 1
        totalPages = 1
        items.removeAll()
        await loadMoreIfNeeded(force: true)
    }
    
    func loadMoreIfNeeded(force: Bool = false, currentItem item: CharacterRM? = nil) async {
        guard !isLoading else { return }
        if !force {
            guard let item = item else { return }
            guard let idx = items.firstIndex(of: item) else { return }
            let threshold = items.index(items.endIndex, offsetBy: -10, limitedBy: items.startIndex) ?? items.startIndex
            guard idx >= threshold else { return }
        }
        guard currentPage <= totalPages else { return }
        
        isLoading = true
        errorMessage = nil
        do {
            let query = CharacterQuery(page: currentPage,
                                       name: searchText.isEmpty ? nil : searchText,
                                       status: statusFilter.isEmpty ? nil : statusFilter)
            let page: PagedResponse<CharacterRM> = try await repo.page(query: query)
            if currentPage == 1 { items = page.results } else { items += page.results }
            totalPages = page.info.pages
            currentPage += 1
        } catch {
            errorMessage = (error as? APIError)?.localizedDescription ?? error.localizedDescription
        }
        isLoading = false
    }
}
