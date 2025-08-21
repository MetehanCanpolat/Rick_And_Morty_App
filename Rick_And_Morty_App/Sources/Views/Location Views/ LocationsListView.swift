//
//   LocationsListView.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//

import SwiftUI

struct LocationsListView: View {
    @StateObject private var vm = LocationsViewModel()
    
    var body: some View {
        NavigationStack {
            List {
                // Basit filtre alanı
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("Tür (örn: Planet)", text: $vm.typeFilter)
                            .textFieldStyle(.roundedBorder)
                        TextField("Boyut (örn: Dimension C-137)", text: $vm.dimensionFilter)
                            .textFieldStyle(.roundedBorder)
                        Button("Filtreyi Uygula") {
                            Task { await vm.refresh() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                
                Section {
                    ForEach(vm.items) { loc in
                        NavigationLink {
                            LocationDetailView(id: loc.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(loc.name).font(.headline)
                                Text("\(loc.type) • \(loc.dimension)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .onAppear { Task { await vm.loadMore(currentItem: loc) } }
                    }
                    
                    if vm.isLoading {
                        HStack { Spacer(); ProgressView(); Spacer() }
                    } else if let err = vm.errorMessage {
                        VStack(spacing: 8) {
                            Text(err).foregroundStyle(.red)
                            Button("Tekrar Dene") { Task { await vm.loadMore(force: true) } }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("Locations")
            .searchable(text: $vm.searchText, prompt: "Lokasyon ara")
            .onChange(of: vm.searchText) { _, _ in Task { await vm.refresh() } }
            .task { await vm.refresh() }
        }
    }
}
