//
//  LyricsPickerView.swift
//  SONG2ART
//
//  Created by Antonio Gredicak Ivicek on 12/2/24.
//

import Foundation
import SwiftUI

struct LyricsPickerView: View {
    @ObservedObject var viewModel: HomeViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedWords: [String] = []
    @State private var isSaved: Bool = false
    @State private var navigateToResultView: Bool = false
    @State private var summarizedText: String?
    @State private var showSummaryAlert = false

    var body: some View {
        NavigationStack {
            VStack {
                Text("\(selectedWords.count) out of up to 5 words selected")
                    .font(.headline)
                    .padding()

                ScrollView {
                    if let lyrics = viewModel.lyrics {
                        let words = lyrics.split(separator: " ").map {
                            String($0)
                        }
                        LazyVGrid(
                            columns: Array(
                                repeating: GridItem(.flexible(), spacing: 10),
                                count: 3), spacing: 10
                        ) {
                            ForEach(Array(words.enumerated()), id: \.offset) {
                                index, word in
                                Button(action: {
                                    if selectedWords.contains(word) {
                                        selectedWords.removeAll { $0 == word }
                                    } else if selectedWords.count < 5 {
                                        selectedWords.append(word)
                                    }
                                }) {
                                    Text(word)
                                        .padding(5)
                                        .frame(maxWidth: .infinity)
                                        .background(
                                            selectedWords.contains(word)
                                                ? Color.orange : Color.gray
                                        )
                                        .foregroundColor(.white)
                                        .cornerRadius(5)
                                }
                            }
                        }
                        .padding()
                    } else {
                        Text("Loading lyrics...")
                            .padding()
                    }
                }

                Spacer()

                Button(action: {
                    if !selectedWords.isEmpty {
                        viewModel.selectedLyricsWords = selectedWords
                        isSaved = true
                        print("Selected words saved: \(selectedWords)")
                    } else {
                        print(
                            "Please select at least one word before continuing."
                        )
                    }
                }) {
                    Text(isSaved ? "Saved" : "Save")
                        .padding()
                        .background(
                            isSaved
                                ? Color.black
                                : (!selectedWords.isEmpty
                                    ? Color.orange : Color.gray)
                        )
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(selectedWords.isEmpty || isSaved)

                Button(action: {
                    Task { await analyzeLyricsSentiment() }
                }) {
                    Text("Analyze Sentiment with AI")
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue.opacity(0.7))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.top, 10)

                NavigationLink(
                    destination: ResultView(viewModel: viewModel),
                    isActive: $navigateToResultView
                ) {
                    Button(action: {
                        navigateToResultView = true
                    }) {
                        Text("Generate Artwork")
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.black, lineWidth: 1)
                            )
                    }
                    .padding(.top, 10)
                }
                .disabled(!isSaved)
            }
            .padding()
            .onAppear {
                Task {
                    await viewModel.fetchLyrics()
                }
            }
            .alert("Sentiment Analysis", isPresented: $showSummaryAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(summarizedText ?? "No analysis available.")
            }
        }
    }

    private func analyzeLyricsSentiment() async {
        guard let lyrics = viewModel.lyrics else {
            print("No lyrics available to analyze.")
            return
        }

        let url = URL(string: "https://api.meaningcloud.com/sentiment-2.1")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let key = "1df89817d927950b1c82bb595b5f4380"

        let bodyParameters = [
            "key": key,
            "txt": lyrics,
            "lang": "auto",
        ]

        let bodyString = bodyParameters.map { "\($0)=\($1)" }.joined(
            separator: "&")
        request.httpBody = bodyString.data(using: .utf8)
        request.addValue(
            "application/x-www-form-urlencoded",
            forHTTPHeaderField: "Content-Type")

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let response = try JSONDecoder().decode(
                MeaningCloudResponse.self, from: data)

            DispatchQueue.main.async {
                if response.status.code == "0" {
                    summarizedText =
                        "Sentiment: \(response.score_tag ?? "Unknown")\nAgreement: \(response.agreement ?? "Unknown")\nConfidence: \(response.confidence ?? "Unknown")"
                } else {
                    summarizedText = "Failed to analyze sentiment."
                }
                showSummaryAlert = true
            }
        } catch {
            print("Error: \(error.localizedDescription)")
            DispatchQueue.main.async {
                summarizedText = "Failed to analyze sentiment."
                showSummaryAlert = true
            }
        }
    }
}

struct MeaningCloudResponse: Codable {
    let status: MeaningCloudStatus
    let score_tag: String?
    let agreement: String?
    let confidence: String?
}

struct MeaningCloudStatus: Codable {
    let code: String
    let msg: String
}
