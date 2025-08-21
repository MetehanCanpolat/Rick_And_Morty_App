//
//  RickAndMortyAPI.swift
//  Rick_And_Morty_App
//
//  Created by Metehan Canpolat on 21.08.2025.
//


import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case response(Int)
    case decoding(Error)
    case transport(Error)
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Geçersiz URL."
        case .response(let code): return "Sunucu hatası: \(code)"
        case .decoding(let e): return "Çözümleme hatası: \(e.localizedDescription)"
        case .transport(let e): return "Ağ hatası: \(e.localizedDescription)"
        case .unknown: return "Bilinmeyen hata."
        }
    }
}

struct CharacterQuery {
    var page: Int? = nil
    var name: String? = nil
    var status: String? = nil    // alive, dead, unknown
    var species: String? = nil
    var type: String? = nil
    var gender: String? = nil    // female, male, genderless, unknown
    
    func asQueryItems() -> [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let page { items.append(.init(name: "page", value: "\(page)")) }
        if let name, !name.isEmpty { items.append(.init(name: "name", value: name)) }
        if let status, !status.isEmpty { items.append(.init(name: "status", value: status)) }
        if let species, !species.isEmpty { items.append(.init(name: "species", value: species)) }
        if let type, !type.isEmpty { items.append(.init(name: "type", value: type)) }
        if let gender, !gender.isEmpty { items.append(.init(name: "gender", value: gender)) }
        return items
    }
}

final class RickAndMortyAPI {
    static let shared = RickAndMortyAPI()
    private init() {
        // URLCache’i büyüt (basit görsel/data cache için)
        let memory = 50 * 1024 * 1024
        let disk = 200 * 1024 * 1024
        URLCache.shared = URLCache(memoryCapacity: memory, diskCapacity: disk)
    }
    
    private let base = URL(string: "https://rickandmortyapi.com/api")!
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .useDefaultKeys
        return d
    }()
    
    func fetchCharacters(query: CharacterQuery) async throws -> PagedResponse<CharacterRM> {
        var components = URLComponents(url: base.appendingPathComponent("character"), resolvingAgainstBaseURL: false)
        components?.queryItems = query.asQueryItems()
        guard let url = components?.url else { throw APIError.invalidURL }
        return try await request(url)
    }
    
    func fetchCharacter(id: Int) async throws -> CharacterRM {
        let url = base.appendingPathComponent("character/\(id)")
        return try await request(url)
    }
    
    func fetchEpisode(id: Int) async throws -> EpisodeRM {
        let url = base.appendingPathComponent("episode/\(id)")
        return try await request(url)
    }
    
    func fetchEpisodes(ids: [Int]) async throws -> [EpisodeRM] {
        let list = ids.map(String.init).joined(separator: ",")
        let url = base.appendingPathComponent("episode/\(list)")
        // API tek veya dizi dönebiliyor; normalize edelim
        do {
            let single: EpisodeRM = try await request(url)
            return [single]
        } catch {
            do {
                let many: [EpisodeRM] = try await request(url)
                return many
            } catch {
                throw error
            }
        }
    }

    private func request<T: Decodable>(_ url: URL) async throws -> T {
        let req = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 15)
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse else { throw APIError.unknown }
            guard (200..<300).contains(http.statusCode) else {
                throw APIError.response(http.statusCode)
            }
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.decoding(error)
            }
        } catch {
            throw APIError.transport(error)
        }
    }
    
    func fetchCharacters(ids: [Int]) async throws -> [CharacterRM] {
        let list = ids.map(String.init).joined(separator: ",")
        let url = base.appendingPathComponent("character/\(list)")
        // Tek karakter veya dizi dönme olasılığına karşı normalize et
        do {
            let single: CharacterRM = try await request(url)
            return [single]
        } catch {
            do {
                let many: [CharacterRM] = try await request(url)
                return many
            } catch {
                throw error
            }
        }
    }
    
    // /episode?page=&name=&episode=
    func fetchEpisodesPage(page: Int? = nil, name: String? = nil, code: String? = nil) async throws -> PagedResponse<EpisodeRM> {
        var components = URLComponents(url: base.appendingPathComponent("episode"), resolvingAgainstBaseURL: false)
        var queries: [URLQueryItem] = []
        if let page { queries.append(.init(name: "page", value: "\(page)")) }
        if let name, !name.isEmpty { queries.append(.init(name: "name", value: name)) }
        if let code, !code.isEmpty { queries.append(.init(name: "episode", value: code)) }
        components?.queryItems = queries
        guard let url = components?.url else { throw APIError.invalidURL }
        return try await request(url)
    }
    
    // /location?page=&name=&type=&dimension=
    func fetchLocationsPage(page: Int? = nil, name: String? = nil, type: String? = nil, dimension: String? = nil) async throws -> PagedResponse<LocationRM> {
        var components = URLComponents(url: base.appendingPathComponent("location"), resolvingAgainstBaseURL: false)
        var queries: [URLQueryItem] = []
        if let page { queries.append(.init(name: "page", value: "\(page)")) }
        if let name, !name.isEmpty { queries.append(.init(name: "name", value: name)) }
        if let type, !type.isEmpty { queries.append(.init(name: "type", value: type)) }
        if let dimension, !dimension.isEmpty { queries.append(.init(name: "dimension", value: dimension)) }
        components?.queryItems = queries
        guard let url = components?.url else { throw APIError.invalidURL }
        return try await request(url)
    }
    
    func fetchLocation(id: Int) async throws -> LocationRM {
           let url = base.appendingPathComponent("location/\(id)")
           return try await request(url)
       }
    
    
}


