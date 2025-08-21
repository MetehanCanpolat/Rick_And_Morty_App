//
//  CharactersListView.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


import SwiftUI
import SwiftData

struct CharactersListView: View {
    @StateObject private var vm = CharactersViewModel()
    @Environment(\.modelContext) private var context
    @Query(sort: \FavoriteCharacter.createdAt, order: .reverse) private var favorites: [FavoriteCharacter]
    
    var body: some View {
        NavigationStack {
            List {
                if !favorites.isEmpty {
                    Section("Favoriler") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(favorites, id: \.id) { fav in
                                    NavigationLink {
                                        CharacterDetailView(id: fav.id)
                                    } label: {
                                        VStack {
                                            AsyncImage(url: URL(string: fav.imageURL)) { img in
                                                img.resizable().scaledToFill()
                                            } placeholder: {
                                                ProgressView()
                                            }
                                            .frame(width: 80, height: 80)
                                            .clipShape(Circle())
                                            
                                            Text(fav.name)
                                                .font(.caption)
                                                .lineLimit(1)
                                        }
                                        .frame(width: 100)
                                    }
                                }
                            }.padding(.vertical, 4)
                        }
                    }
                }
                
                Section {
                    Picker("Durum", selection: $vm.statusFilter) {
                        Text("Hepsi").tag("")
                        Text("Alive").tag("alive")
                        Text("Dead").tag("dead")
                        Text("Unknown").tag("unknown")
                    }
                    .pickerStyle(.segmented)
                }
                
                Section {
                    ForEach(vm.items) { ch in
                        NavigationLink {
                            CharacterDetailView(id: ch.id)
                        } label: {
                            HStack(spacing: 12) {
                                AsyncImage(url: URL(string: ch.image)) { img in
                                    img.resizable().scaledToFill()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 60, height: 60)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(ch.name).font(.headline)
                                    Text("\(ch.species) • \(ch.status.capitalized)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .onAppear {
                                Task { await vm.loadMoreIfNeeded(currentItem: ch) }
                            }
                        }
                    }
                    
                    if vm.isLoading {
                        HStack { Spacer(); ProgressView(); Spacer() }
                    }
                    
                    if let err = vm.errorMessage {
                        VStack(spacing: 8) {
                            Text(err).foregroundStyle(.red)
                            Button("Tekrar Dene") {
                                Task { await vm.loadMoreIfNeeded(force: true) }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("Rick & Morty")
            .searchable(text: $vm.searchText, placement: .navigationBarDrawer, prompt: "Karakter ara")
            .onChange(of: vm.searchText) { _, _ in
                Task { await vm.refresh() }
            }
            .onChange(of: vm.statusFilter) { _, _ in
                Task { await vm.refresh() }
            }
            .task {
                await vm.refresh()
            }
        }
    }
}
