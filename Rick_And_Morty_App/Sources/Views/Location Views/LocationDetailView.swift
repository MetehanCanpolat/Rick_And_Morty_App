//
//  LocationDetailView.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


import SwiftUI

struct LocationDetailView: View {
    let id: Int
    @StateObject private var vm: LocationDetailViewModel
    
    init(id: Int) {
        self.id = id
        _vm = StateObject(wrappedValue: LocationDetailViewModel(id: id))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let loc = vm.location {
                    // Başlık
                    VStack(alignment: .leading, spacing: 6) {
                        Text(loc.name)
                            .font(.largeTitle).bold()
                            .lineLimit(2)
                        Text("\(loc.type) • \(loc.dimension)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    // Residents
                    if vm.isLoading {
                        ProgressView("Sakinler yükleniyor…")
                            .frame(maxWidth: .infinity, alignment: .center)
                    } else if !vm.residents.isEmpty {
                        Text("Residents")
                            .font(.title2).bold()
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
                            ForEach(vm.residents) { ch in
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
                        Text("Bu lokasyonda kayıtlı sakin bulunamadı.")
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
        .navigationTitle("Location")
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.load() }
    }
}