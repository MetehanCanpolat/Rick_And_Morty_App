//
//  CharacterDetailView.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


import SwiftUI
import SwiftData

struct CharacterDetailView: View {
    let id: Int
    @StateObject private var vm: CharacterDetailViewModel
    @Environment(\.modelContext) private var context
    @Query private var favorites: [FavoriteCharacter]
    
    init(id: Int) {
        self.id = id
        _vm = StateObject(wrappedValue: CharacterDetailViewModel(id: id))
        // Query filtrelemesi (id eşleşen favori)
        _favorites = Query(filter: #Predicate<FavoriteCharacter> { $0.id == id })
    }
    
    private var isFav: Bool { favorites.first != nil }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let ch = vm.character {
                    AsyncImage(url: URL(string: ch.image)) { img in
                        img.resizable().scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(height: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    HStack {
                        Text(ch.name).font(.largeTitle).bold()
                        Spacer()
                        Button {
                            toggleFavorite(ch)
                        } label: {
                            Image(systemName: isFav ? "heart.fill" : "heart")
                                .imageScale(.large)
                                .foregroundStyle(isFav ? .red : .primary)
                                .padding(8)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .accessibilityLabel(isFav ? "Favoriden çıkar" : "Favoriye ekle")
                    }
                    
                    Group {
                        LabeledContent("Durum", value: ch.status.capitalized)
                        LabeledContent("Tür", value: ch.species.isEmpty ? "-" : ch.species)
                        LabeledContent("Cinsiyet", value: ch.gender)
                        LabeledContent("Origin", value: ch.origin.name)
                        LabeledContent("Konum", value: ch.location.name)
                    }
                    .font(.body)
                    
                    if vm.isLoading {
                        ProgressView("Bölümler yükleniyor…")
                    } else if !vm.episodes.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Bölümler").font(.title2).bold()
                            ForEach(vm.episodes) { ep in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(ep.name).font(.headline)
                                    Text("\(ep.episode) • \(ep.air_date)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 6)
                                Divider()
                            }
                        }
                    }
                } else if vm.isLoading {
                    ProgressView("Yükleniyor…")
                } else if let err = vm.errorMessage {
                    VStack(spacing: 8) {
                        Text(err).foregroundStyle(.red)
                        Button("Tekrar Dene") { Task { await vm.load() } }
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Detay")
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.load() }
    }
    
    private func toggleFavorite(_ ch: CharacterRM) {
        if let exist = favorites.first {
            context.delete(exist)
        } else {
            let fav = FavoriteCharacter(id: ch.id, name: ch.name, imageURL: ch.image)
            context.insert(fav)
        }
        try? context.save()
    }
}
