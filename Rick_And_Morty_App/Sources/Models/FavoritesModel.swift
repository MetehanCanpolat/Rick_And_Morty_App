//
//  FavoritesModel.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//

import Foundation
import SwiftData

@Model
final class FavoriteCharacter {
    @Attribute(.unique) var id: Int
    var name: String
    var imageURL: String
    var createdAt: Date   // <-- default kaldırıldı
    
    init(id: Int, name: String, imageURL: String, createdAt: Date = .init()) {
        self.id = id
        self.name = name
        self.imageURL = imageURL
        self.createdAt = createdAt   // <-- burada set ediliyor
    }
}
