//
//  EpisodesListView.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//

// EpisodesListView.swift
import SwiftUI

struct EpisodesListView: View {
    @StateObject private var vm = EpisodesViewModel()
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.items) { ep in
                    NavigationLink {
                        EpisodeDetailView(id: ep.id)   // ⬅️ Detay sayfası
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ep.name).font(.headline)
                            Text("\(ep.episode) • \(ep.air_date)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onAppear { Task { await vm.loadMore(currentItem: ep) } }
                }
                
                if vm.isLoading {
                    HStack { Spacer(); ProgressView(); Spacer() }
                } else if let err = vm.errorMessage {
                    VStack(spacing: 8) {
                        Text(err).foregroundStyle(.red)
                        Button("Tekrar Dene") { Task { await vm.loadMore(force: true) } }
                    }.frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Episodes")
            .searchable(text: $vm.searchText, prompt: "Bölüm ara (isim / SxxExx)")
            .onChange(of: vm.searchText) { _, _ in Task { await vm.refresh() } }
            .task { await vm.refresh() }
        }
    }
}
