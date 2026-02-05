//
//  ResultView.swift
//  SONG2ART
//
//  Created by Antonio Gredicak Ivicek on 12/2/24.
//

import Photos
import SwiftUI

struct ResultView: View {
    @ObservedObject var viewModel: HomeViewModel
    @State private var savedImages: [UIImage] = []
    @State private var showGallery = false
    @State private var imageName: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isGenerating = true
    @State private var isSharing = false

    var body: some View {
        VStack {
            Text("Generated Artwork")
                .font(.largeTitle)
                .padding()

            if isGenerating {
                VStack {
                    ProgressView("Generating Artwork...")
                        .progressViewStyle(CircularProgressViewStyle())
                        .padding()
                    Text("Please wait while your artwork is being created.")
                        .foregroundColor(.gray)
                }
                .frame(width: 300, height: 300)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
                .padding()
            } else if let image = viewModel.generatedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 300)
                    .padding()

                VStack {
                    TextField("Enter name for artwork", text: $imageName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()

                    HStack {
                        Button(action: {
                            saveImageToLibrary(image)
                        }) {
                            Text("Save to Gallery")
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(8)
                        }

                        Button(action: {
                            isSharing = true
                        }) {
                            Text("More")
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.green)
                                .cornerRadius(8)
                        }
                    }
                    .padding()
                }
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.5))
                    .frame(width: 300, height: 300)
                    .overlay(Text("No Artwork Found").foregroundColor(.white))
                    .padding()
            }

            Spacer()
        }
        .navigationTitle("Result View")
        .onAppear {
            Task {
                isGenerating = true
                await viewModel.generatePollinationsAIImage()
                isGenerating = false
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Notification"), message: Text(alertMessage),
                dismissButton: .default(Text("OK")))
        }
        .sheet(isPresented: $isSharing) {
            if let image = viewModel.generatedImage {
                ActivityView(items: [image])
            }
        }
    }

    func saveImageToLibrary(_ image: UIImage) {
        guard !imageName.isEmpty else {
            alertMessage =
                "Please provide a name for the artwork before saving."
            showAlert = true
            return
        }

        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        alertMessage =
            "Artwork saved to Photo Library with name \"\(imageName)\"."
        showAlert = true

        savedImages.append(image)
        imageName = ""
    }
}
