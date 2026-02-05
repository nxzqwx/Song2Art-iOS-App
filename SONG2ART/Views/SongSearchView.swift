//
//  SongSearchView.swift
//  SONG2ART
//
//  Created by Antonio Gredicak Ivicek on 12/2/24.
//

import SwiftUI

struct SongSearchView: View {
    @ObservedObject var viewModel: HomeViewModel
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack {
            TextField("Search for songs...", text: $viewModel.searchTerm)
                .padding()
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onSubmit {
                    Task {
                        await viewModel.searchForSongs()
                    }
                }
                .onChange(of: viewModel.searchTerm) { newValue in
                    if !newValue.isEmpty {
                        Task {
                            await viewModel.searchForSongs()
                        }
                    }
                }

            if viewModel.searchResults.isEmpty && !viewModel.searchTerm.isEmpty
            {
                ProgressView("Searching...")
                    .progressViewStyle(CircularProgressViewStyle())
                    .padding()
            }

            if !viewModel.searchResults.isEmpty {
                List(viewModel.searchResults, id: \.id) { song in
                    VStack(alignment: .leading) {
                        Text("\(song.title) - \(song.artist)")
                            .font(.headline)

                        Button(action: {
                            viewModel.selectedSong = song
                            viewModel.songTitle = song.title
                            viewModel.songArtist = song.artist
                        }) {
                        }
                    }
                    .padding()
                }
                .listStyle(PlainListStyle())
                .scrollContentBackground(.hidden)
                .background(
                    colorScheme == .dark
                        ? Color(white: 0.1) : Color(white: 0.97)
                )
            }
        }
        .padding()
    }
}
