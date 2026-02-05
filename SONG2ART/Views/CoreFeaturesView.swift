//
//  CoreFeaturesView.swift
//  SONG2ART
//
//  Created by Antonio Gredicak Ivicek on 12/2/24.
//

import AVFoundation
import Foundation
import MobileCoreServices
import SwiftUI
import UniformTypeIdentifiers

struct CoreFeaturesView: View {
    @State private var showDocumentPicker = false
    @State private var importedFileURL: URL?
    @State private var audioPlayer: AVAudioPlayer?
    @State private var isPlaying = false

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                Button(action: togglePlayPause) {
                    VStack {
                        Image(
                            systemName: isPlaying
                                ? "pause.circle.fill"
                                : (importedFileURL == nil
                                    ? "plus.circle.fill" : "play.circle.fill")
                        )
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 100, height: 100)
                        Text(
                            importedFileURL == nil
                                ? "Import Song" : (isPlaying ? "Pause" : "Play")
                        )
                        .font(.title2)
                        .padding(.top, 8)
                    }
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height / 2
                    )
                    .background(
                        importedFileURL == nil
                            ? Color.blue.opacity(0.2)
                            : (isPlaying
                                ? Color.red.opacity(0.2)
                                : Color.purple.opacity(0.2))
                    )
                    .foregroundColor(
                        importedFileURL == nil
                            ? .blue : (isPlaying ? .red : .yellow))
                }

                Divider()
                    .padding(.vertical, 0)

                Button(action: {
                    print("Analyze Song Lyrics button tapped.")
                }) {
                    VStack {
                        Image(systemName: "chart.bar")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 100, height: 100)
                        Text("Analyze Song Lyrics (Unavailable from here)")
                            .font(.title2)
                            .padding(.top, 8)
                    }
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height / 2
                    )
                    .background(Color.green.opacity(0.2))
                    .foregroundColor(.green)
                }
            }
            .sheet(isPresented: $showDocumentPicker) {
                DocumentPickerView(importedFileURL: $importedFileURL)
            }

            if importedFileURL != nil {
                Text("Imported File Successfully")
                    .padding()
            }
        }
        .edgesIgnoringSafeArea(.all)
    }

    func togglePlayPause() {
        if importedFileURL == nil {
            showDocumentPicker = true
            return
        }

        if let player = audioPlayer, player.isPlaying {
            player.pause()
            isPlaying = false
            print("Paused the audio.")
        } else {
            playSong()
        }
    }

    func playSong() {
        guard let url = importedFileURL else { return }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            isPlaying = true
            print("Started playing audio from URL: \(url)")
        } catch {
            print("Failed to play audio: \(error.localizedDescription)")
        }
    }
}

struct DocumentPickerView: UIViewControllerRepresentable {
    @Binding var importedFileURL: URL?

    func makeUIViewController(context: Context)
        -> UIDocumentPickerViewController
    {
        let supportedTypes: [UTType] = [UTType.audio]
        let picker = UIDocumentPickerViewController(
            forOpeningContentTypes: supportedTypes, asCopy: true)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(
        _ uiViewController: UIDocumentPickerViewController, context: Context
    ) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(importedFileURL: $importedFileURL)
    }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        @Binding var importedFileURL: URL?

        init(importedFileURL: Binding<URL?>) {
            _importedFileURL = importedFileURL
        }

        func documentPicker(
            _ controller: UIDocumentPickerViewController,
            didPickDocumentsAt urls: [URL]
        ) {
            if let url = urls.first {
                importedFileURL = url
                print("Selected file URL: \(url)")
            }
            controller.dismiss(animated: true, completion: nil)
        }

        func documentPickerWasCancelled(
            _ controller: UIDocumentPickerViewController
        ) {
            print("User cancelled document picker")
            controller.dismiss(animated: true, completion: nil)
        }
    }
}
