//
//  Rick_And_Morty_AppApp.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//

// RickAndMortyApp.swift
import SwiftUI
import SwiftData


@main
struct Rick_And_Morty_App: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([FavoriteCharacter.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        return try! ModelContainer(for: schema, configurations: [config])
    }()
    
    var body: some Scene {
        WindowGroup {
            RootTabView() // <-- Artık TabView kök
        }
        .modelContainer(sharedModelContainer)
    }
}
