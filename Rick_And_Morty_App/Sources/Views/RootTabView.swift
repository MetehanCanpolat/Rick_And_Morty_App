//
//  RootTabView.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//

// RootTabView.swift
import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            // 1) Characters
                        NavigationStack {
                            // Eğer iki yaklaşım arasında geçiş istiyorsan:
                            // CharactersTabSwitcherView()
                            CharactersListView()
                        }
                        .tabItem {
                            Image(systemName: "person.3.fill")
                            Text("Characters")
                        }
                        .accessibilityLabel("Characters Tab")
                        
                        // 2) Episodes
                        NavigationStack {
                            EpisodesListView()
                        }
                        .tabItem {
                            Image(systemName: "film.fill")
                            Text("Episodes")
                        }
                        .accessibilityLabel("Episodes Tab")
                        
                        // 3) Locations
                        NavigationStack {
                            LocationsListView()
                        }
                        .tabItem {
                            Image(systemName: "mappin.and.ellipse")
                            Text("Locations")
                        }
                        .accessibilityLabel("Locations Tab")
        }
    }
}
