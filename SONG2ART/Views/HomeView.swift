//
//  HomeView.swift
//  SONG2ART
//
//  Created by Antonio Gredicak Ivicek on 12/2/24.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var showSearchResults = false
    @State private var showLyricsPicker = false
    @State private var isDarkMode = false
    @State private var showCoreFeatures = false

    var body: some View {
        ZStack {
            Color(isDarkMode ? Color(white: 0.1) : Color(white: 0.97))
                .edgesIgnoringSafeArea(.all)

            VStack {
                Spacer()

                Image(isDarkMode ? "logotext1" : "logotext2")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .shadow(color: .gray.opacity(0.5), radius: 5, x: 0, y: 2)
                    .padding()
                    .padding(.top, 25)

                if !showSearchResults {
                    TextField(
                        "Enter song or artist name", text: $viewModel.searchTerm
                    )
                    .padding()
                    .background(
                        isDarkMode ? Color(white: 0.1) : Color(white: 0.97)
                    )
                    .cornerRadius(10)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
                    .accentColor(isDarkMode ? .black : .blue)
                    .foregroundColor(isDarkMode ? .black : .black)
                }

                Button(action: {
                    if showSearchResults {
                        viewModel.resetState()
                        showSearchResults.toggle()
                    } else {
                        showSearchResults.toggle()
                        Task { await viewModel.searchForSongs() }
                    }
                }) {
                    Text(showSearchResults ? "Back" : "Search for a song")
                        .font(.headline)
                        .padding()
                        .background(isDarkMode ? Color.white : Color.orange)
                        .foregroundColor(isDarkMode ? .black : .white)
                        .cornerRadius(10)
                }
                .padding()

                if showSearchResults {
                    SongSearchView(viewModel: viewModel)
                }

                if viewModel.selectedSong == nil {
                    Button(action: {
                        viewModel.tutorialPage = 0
                        viewModel.showTutorial = true
                    }) {
                        Text("How to Use the App")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                isDarkMode
                                    ? Color(white: 0.1) : Color(white: 0.97)
                            )
                            .foregroundColor(isDarkMode ? .white : .black)
                            .cornerRadius(10)
                            .padding(.horizontal)
                    }
                    .sheet(isPresented: $viewModel.showTutorial) {
                        TutorialPagesView(currentPage: $viewModel.tutorialPage)
                        {
                            viewModel.showTutorial = false
                        }
                    }
                }

                if let songTitle = viewModel.songTitle,
                    let songArtist = viewModel.songArtist
                {
                    Text("Selected Song: \(songTitle) by \(songArtist)")
                        .padding()
                        .foregroundColor(isDarkMode ? .white : .black)

                    Button(action: {
                        showLyricsPicker = true
                    }) {
                        Text("Open Lyrics")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isDarkMode ? Color.white : Color.black)
                            .foregroundColor(isDarkMode ? .black : .white)
                            .cornerRadius(10)
                            .padding(.horizontal)
                    }
                }

                Spacer()

                if !showSearchResults {
                    Button(action: {
                        showCoreFeatures = true
                    }) {
                        Text("Extra Features")
                            .font(.headline)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(
                                isDarkMode
                                    ? Color.gray.opacity(0.8) : Color.gray
                            )
                            .foregroundColor(.white)
                            .cornerRadius(30)
                    }
                    .padding(.bottom, 10)
                    .sheet(isPresented: $showCoreFeatures) {
                        CoreFeaturesView()
                    }
                }

                HStack(spacing: 15) {
                    Text("Dark Mode")
                        .font(.headline)
                        .foregroundColor(isDarkMode ? .white : .black)

                    Toggle("", isOn: $isDarkMode)
                        .labelsHidden()
                }
                .padding()
            }
        }
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showLyricsPicker) {
            LyricsPickerView(viewModel: viewModel)
        }
    }
}
