//
//  EpisodeDetailView.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


// EpisodeDetailView.swift
import SwiftUI

struct EpisodeDetailView: View {
    let id: Int
    @StateObject private var vm: EpisodeDetailViewModel
    
    init(id: Int) {
        self.id = id
        _vm = StateObject(wrappedValue: EpisodeDetailViewModel(id: id))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let ep = vm.episode {
                    // Bölüm başlık alanı
                    VStack(alignment: .leading, spacing: 6) {
                        Text(ep.name)
                            .font(.largeTitle).bold()
                            .lineLimit(2)
                        Text("\(ep.episode) • \(ep.air_date)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    // Karakterler
                    if vm.isLoading {
                        ProgressView("Karakterler yükleniyor…")
                            .frame(maxWidth: .infinity, alignment: .center)
                    } else if !vm.characters.isEmpty {
                        Text("Karakterler")
                            .font(.title2).bold()
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
                            ForEach(vm.characters) { ch in
                                NavigationLink {
                                    CharacterDetailView(id: ch.id)
                                } label: {
                                    VStack(spacing: 8) {
                                        AsyncImage(url: URL(string: ch.image)) { img in
                                            img.resizable().scaledToFill()
                                        } placeholder: {
                                            ProgressView()
                                        }
                                        .frame(height: 140)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        
                                        Text(ch.name)
                                            .font(.subheadline)
                                            .multilineTextAlignment(.center)
                                            .lineLimit(2)
                                            .frame(maxWidth: .infinity)
                                        
                                        Text(ch.status.capitalized)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(8)
                                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    } else {
                        Text("Bu bölümde iliştirilmiş karakter bulunamadı.")
                            .foregroundStyle(.secondary)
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
        .navigationTitle("Episode")
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.load() }
    }
}