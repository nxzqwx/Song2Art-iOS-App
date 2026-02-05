//
//  SONG.swift
//  SONG2ART
//
//  Created by Antonio Gredicak Ivicek on 12/2/24.
//

import Foundation

struct Song: Identifiable, Codable {
    let id: Int
    let title: String
    let artist: String
    let url: String?
    let albumName: String?
    let trackLength: Int?

    init(
        id: Int, title: String, artist: String, url: String? = nil,
        albumName: String? = nil, trackLength: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.url = url
        self.albumName = albumName
        self.trackLength = trackLength
    }

    init(from result: GeniusSearchResult) {
        self.id = result.id
        self.title = result.title
        self.artist = result.primaryArtist.name
        self.url = result.url
        self.albumName = result.albumName
        self.trackLength = result.trackLength
    }
}

struct GeniusSearchResponse: Codable {
    let response: GeniusResponse
}

struct GeniusResponse: Codable {
    let hits: [GeniusHit]
}

struct GeniusHit: Codable {
    let result: GeniusSearchResult
}

struct GeniusSearchResult: Codable {
    let id: Int
    let title: String
    let primaryArtist: GeniusArtist
    let url: String
    let albumName: String?
    let trackLength: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case primaryArtist = "primary_artist"
        case url
        case albumName = "album_name"
        case trackLength = "track_length"
    }
}

struct GeniusArtist: Codable {
    let name: String
}

struct GeniusSongResponse: Codable {
    let response: GeniusSongData
}

struct GeniusSongData: Codable {
    let song: GeniusSong
}

struct GeniusSong: Codable {
    let id: Int
    let title: String
    let artistName: String
    let url: String
    let path: String?
    let albumName: String?
    let trackLength: Int?
}

struct LyricsResponse: Codable {
    let lyrics: String
}

