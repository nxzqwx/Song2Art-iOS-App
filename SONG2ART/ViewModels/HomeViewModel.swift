//
//  HomeViewModel.swift
//  SONG2ART
//
//  Created by Antonio Gredicak Ivicek on 12/2/24.
//

import Foundation
import MusicKit
import SwiftSoup
import SwiftUI

@MainActor
class HomeViewModel: ObservableObject {
    @Published var searchTerm: String = ""
    @Published var selectedSong: Song? = nil
    @Published var songTitle: String? = nil
    @Published var songArtist: String? = nil
    @Published var lyrics: String? = nil
    @Published var showTutorial: Bool = false
    @Published var tutorialPage: Int = 0
    @Published var searchResults: [Song] = []
    @Published var selectedLyricsWords: [String] = []
    @Published var generatedImage: UIImage? = nil

    private let geniusAccessToken =
        "wHJqojgwE2X7Uf_PoqGIHy0Q5I1b9yvSSc660qRPetbwo1SXe19svhVOYPi3Gx-d"

    func searchForSongs() async {
        let encodedSearchTerm =
            searchTerm.addingPercentEncoding(
                withAllowedCharacters: .urlQueryAllowed) ?? ""
        let searchURL = "https://api.genius.com/search?q=\(encodedSearchTerm)"

        guard let url = URL(string: searchURL) else { return }

        var request = URLRequest(url: url)
        request.setValue(
            "Bearer \(geniusAccessToken)", forHTTPHeaderField: "Authorization")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)

            let decoder = JSONDecoder()
            if let jsonResponse = try? decoder.decode(
                GeniusSearchResponse.self, from: data)
            {
                self.searchResults = jsonResponse.response.hits.compactMap {
                    hit in
                    Song(from: hit.result)
                }
            }
        } catch {
            print("Error during song search: \(error.localizedDescription)")
        }
    }

    func fetchLyrics() async {
        guard let selectedSong = selectedSong else { return }

        let songTitle = selectedSong.title
        let artistName = selectedSong.artist

        await fetchLyricsFromLyricsOvh(
            songTitle: songTitle, artistName: artistName)
    }

    private func fetchLyricsFromLyricsOvh(songTitle: String, artistName: String)
        async
    {
        let encodedSongTitle =
            songTitle.addingPercentEncoding(
                withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encodedArtistName =
            artistName.addingPercentEncoding(
                withAllowedCharacters: .urlQueryAllowed) ?? ""

        let lyricsURLString =
            "https://api.lyrics.ovh/v1/\(encodedArtistName)/\(encodedSongTitle)"
        guard let url = URL(string: lyricsURLString) else {
            self.lyrics = "Invalid URL for lyrics search"
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            if let httpResponse = response as? HTTPURLResponse,
                httpResponse.statusCode == 200
            {
                if let rawString = String(data: data, encoding: .utf8) {
                    let decoder = JSONDecoder()
                    do {
                        let lyricsResponse = try decoder.decode(
                            LyricsResponse.self, from: data)
                        self.lyrics = lyricsResponse.lyrics
                    } catch {
                        print("Error decoding lyrics response: \(error)")
                        self.lyrics = "Could not parse lyrics response"
                    }
                }
            } else if let httpResponse = response as? HTTPURLResponse,
                httpResponse.statusCode == 404
            {
                self.lyrics =
                    "No lyrics found for \(songTitle) by \(artistName)"
            } else {
                self.lyrics = "Error with request to lyrics API"
            }
        } catch {
            print("Error fetching lyrics from Lyrics.ovh: \(error)")
            self.lyrics = "Error fetching lyrics: \(error.localizedDescription)"
        }
    }

    func resetState() {
        selectedSong = nil
        songTitle = nil
        songArtist = nil
        lyrics = nil
        searchTerm = ""
        searchResults = []
        selectedLyricsWords = []
    }

    func generatePollinationsAIImage() async {
        guard selectedLyricsWords.count <= 5 else {
            print("Select up to 5 words to generate artwork.")
            return
        }

        let promptString = selectedLyricsWords.joined(separator: " ")

        let encodedPrompt =
            promptString.addingPercentEncoding(
                withAllowedCharacters: .urlQueryAllowed) ?? ""
        let apiURLString =
            "https://image.pollinations.ai/prompt/\(encodedPrompt)?width=1024&height=1024"

        guard let url = URL(string: apiURLString) else {
            print("Invalid API URL")
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            if let httpResponse = response as? HTTPURLResponse,
                httpResponse.statusCode == 200
            {
                if let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self.generatedImage = image
                        print(
                            "Image successfully generated with Pollinations AI."
                        )
                    }
                }
            } else {
                print(
                    "Failed with response code: \((response as? HTTPURLResponse)?.statusCode ?? 0)"
                )
            }
        } catch {
            print(
                "Pollinations AI request failed with error: \(error.localizedDescription)"
            )
        }
    }
}
