//
//  TutorialPagesView.swift
//  SONG2ART
//
//  Created by Antonio Gredicak Ivicek on 12/2/24.
//

import SwiftUI

struct TutorialPagesView: View {
    @Binding var currentPage: Int
    let onFinish: () -> Void

    let pages = [
        (
            "picture1TUT",
            "Welcome to Song2Art! This app creates AI art from the lyrics of your favorite songs."
        ),
        (
            "picture2TUT",
            "Pick a song you like and then click on the Open Lyrics button."
        ),
        (
            "picture3TUT",
            "Select up to 5 words from the song lyrics and save them."
        ),
        (
            "picture4TUT",
            "Click on generate artwork, and wait until it is finished!"
        ),
        (
            "picture5TUT",
            "Save the generated image to your phone gallery or share it with your friends!"
        ),
        ("picture4", "Let’s get started!"),
    ]

    var body: some View {
        ZStack {
            Color.black
                .opacity(0.7)
                .edgesIgnoringSafeArea(.all)

            VStack {
                Spacer()

                Image(pages[currentPage].0)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .shadow(color: .black, radius: 4, x: 0, y: 2)

                Spacer()

                Text(pages[currentPage].1)
                    .font(.title2)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding()
                    .foregroundColor(.white)
                    .shadow(color: .black, radius: 4, x: 0, y: 2)

                Spacer()

                HStack {
                    if currentPage > 0 {
                        Button(action: {
                            currentPage -= 1
                        }) {
                            Text("Back")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .padding()
                                .background(Color.gray.opacity(0.6))
                                .cornerRadius(10)
                                .foregroundColor(.white)
                        }
                    }

                    Spacer()

                    if currentPage < pages.count - 1 {
                        Button(action: {
                            currentPage += 1
                        }) {
                            Text("Next")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .padding()
                                .background(Color.orange)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    } else {
                        Button(action: {
                            onFinish()
                        }) {
                            Text("Exit")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .padding()
                                .background(Color.red)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding()
    }
}
