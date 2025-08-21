//
//  LocationsViewModel.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


import Foundation
import Observation

@MainActor
final class LocationsViewModel: ObservableObject {
    @Published private(set) var items: [LocationRM] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    @Published var searchText: String = ""
    @Published var typeFilter: String = ""       // Örn: "Planet"
    @Published var dimensionFilter: String = ""  // Örn: "Dimension C-137"
    
    private var currentPage = 1
    private var totalPages = 1
    
    func refresh() async {
        currentPage = 1
        totalPages = 1
        items.removeAll()
        await loadMore(force: true)
    }
    
    func loadMore(force: Bool = false, currentItem item: LocationRM? = nil) async {
        guard !isLoading else { return }
        if !force, let item, let idx = items.firstIndex(of: item) {
            let threshold = max(items.count - 10, 0)
            guard idx >= threshold else { return }
        }
        guard currentPage <= totalPages else { return }
        
        isLoading = true
        errorMessage = nil
        do {
            let page: PagedResponse<LocationRM> = try await RickAndMortyAPI.shared.fetchLocationsPage(
                page: currentPage,
                name: searchText.isEmpty ? nil : searchText,
                type: typeFilter.isEmpty ? nil : typeFilter,
                dimension: dimensionFilter.isEmpty ? nil : dimensionFilter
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
