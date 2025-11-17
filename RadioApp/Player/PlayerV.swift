//
//  PlayerV.swift
//  RadioApp
//  Created by B.RF Group on 03.11.2025.
//
import SwiftUI

fileprivate let HORIZONTAL_SPACING: CGFloat = 24

struct PlayerV: View {
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    @StateObject var viewModel: PlayerVM
    @StateObject var radioPlayer = RadioPlayer()
    @ObservedObject var radioFetcher = RadioFetcher.shared
    var playlists: [MusicM]
    
    var body: some View {
        ZStack {
            Color.primary_color.edgesIgnoringSafeArea(.all)
            
            VStack(alignment: .center, spacing: 0) {
                HStack(alignment: .center) {
                    Button(action: { self.presentationMode.wrappedValue.dismiss() }) {
                        Image.close.resizable().frame(width: 20, height: 20)
                            .padding(8).background(Color.primary_color)
                            .cornerRadius(20).modifier(NeuShadow())
                    }
                    Spacer()
                    Button(action: { toggleFavorite() }) {
                        Image(systemName: radioFetcher.favEfirs.contains(where: { $0.name == viewModel.model.name }) ? "heart.fill" : "heart")
                            .resizable().frame(width: 20, height: 20)
                            .foregroundColor(.red)
                            .padding(12).background(Color.primary_color)
                            .cornerRadius(20).modifier(NeuShadow())
                    }
                    Button(action: {  }) {
                        Image.options.resizable().frame(width: 16, height: 16)
                            .padding(12).background(Color.primary_color)
                            .cornerRadius(20).modifier(NeuShadow())
                    }
                }.padding(.horizontal, HORIZONTAL_SPACING).padding(.top, 12)
                
                PlayerDiscV(coverImage: viewModel.model.imageUrl)
                
                Text(viewModel.model.name).foregroundColor(.text_primary)
                    .foregroundColor(.black)
                    .bold()
                    .padding(.top, 12)
                
                Spacer()
                
                HStack(alignment: .center, spacing: 12) {
                    Text("01:34").foregroundColor(.text_primary)
                        .bold()
                    Slider(value: $radioPlayer.player.volume, in: 0...1)
                        .accentColor(.main_white)
                    Button(action: { toggleFavorite() }) {
                        Image(systemName: radioFetcher.favEfirs.contains(where: { $0.name == viewModel.model.name }) ? "heart.fill" : "heart")
                            .resizable().frame(width: 20, height: 20)
                            .foregroundColor(.red)
                    }
                }.padding(.horizontal, 45)
                
                Spacer()
                
                HStack(alignment: .center) {
                    Button(action: { playPrevious() }) {
                        Image.next.resizable().frame(width: 18, height: 18)
                            .rotationEffect(Angle(degrees: 180))
                            .padding(24).background(Color.primary_color)
                            .cornerRadius(40).modifier(NeuShadow())
                    }
                    Spacer()
                    Button(action: { playPause(efir: viewModel.model) }) {
                        (viewModel.isPlaying ? Image.pause : Image.play)
                            .resizable().frame(width: 28, height: 28)
                            .padding(50).background(Color.main_color)
                            .cornerRadius(70).modifier(NeuShadow())
                    }
                    Spacer()
                    Button(action: { playNext() }) {
                        Image.next.resizable().frame(width: 18, height: 18)
                            .padding(24).background(Color.primary_color)
                            .cornerRadius(40).modifier(NeuShadow())
                    }
                }.padding(.horizontal, 32)
            }
            .padding(.bottom, HORIZONTAL_SPACING)
            .animation(.spring())
            .onAppear {
                playPause(efir: viewModel.model)
                if radioFetcher.favEfirs.contains(where: { $0.name == viewModel.model.name }) {
                    viewModel.liked = true
                } else {
                    viewModel.liked = false
                }
            }
        }
    }

    private func playPause(efir: MusicM) {
        viewModel.isPlaying.toggle()
        if efir != radioPlayer.efir {
            radioPlayer.initPlayer(url: efir.streamUrl.absoluteString)
            radioPlayer.play(efir)
        } else if !radioPlayer.isPlaying {
            radioPlayer.play(efir)
        } else {
            radioPlayer.stop()
        }
    }

    private func playNext() {
        guard let currentIndex = playlists.firstIndex(where: { $0.id == viewModel.model.id }) else { return }
        let nextIndex = (currentIndex + 1) % playlists.count
        let nextMusic = playlists[nextIndex]

        radioPlayer.stop()
        radioPlayer.initPlayer(url: nextMusic.streamUrl.absoluteString)
        radioPlayer.play(nextMusic)

        viewModel.model = nextMusic
        viewModel.isPlaying = true
    }

    private func playPrevious() {
        guard let currentIndex = playlists.firstIndex(where: { $0.id == viewModel.model.id }) else { return }
        let prevIndex = (currentIndex - 1 + playlists.count) % playlists.count
        let prevMusic = playlists[prevIndex]

        radioPlayer.stop()
        radioPlayer.initPlayer(url: prevMusic.streamUrl.absoluteString)
        radioPlayer.play(prevMusic)

        viewModel.model = prevMusic
        viewModel.isPlaying = true
    }
    // MARK: - Favorites
    private func toggleFavorite() {
        if radioFetcher.favEfirs.contains(where: { $0.name == viewModel.model.name }) {
            radioFetcher.favDel(efir: viewModel.model)
        } else {
            radioFetcher.favAdd(efir: viewModel.model)
        }
    }
}
