//
//  Models.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


import Foundation

struct PagedResponse<T: Decodable>: Decodable {
    let info: PageInfo
    let results: [T]
    
    struct PageInfo: Decodable {
        let count: Int
        let pages: Int
        let next: String?
        let prev: String?
    }
}

struct CharacterRM: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: LocationRef
    let location: LocationRef
    let image: String
    let episode: [String]
    let url: String
    let created: String
    
    struct LocationRef: Decodable, Hashable {
        let name: String
        let url: String
    }
}

struct EpisodeRM: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let air_date: String
    let episode: String
    let characters: [String]
    let url: String
    let created: String
}

struct LocationRM: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let type: String
    let dimension: String
    let residents: [String]
    let url: String
    let created: String
}
