//
//  HomeV.swift
//  RadioApp
//  Created by B.RF Group on 03.11.2025.
//

import SwiftUI

struct HomeV: View {
    @StateObject private var viewModel = HomeVM()
    @State private var searchText = ""
    @State private var searchTapped = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.primary_color.ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    HomeHeaderV(
                        headerStr: viewModel.headerStr,
                        onTapSearch: {
                            searchTapped.toggle()
                        }
                    )
                    
                    HomePlaylistV(
                        playlists: viewModel.displayedList.filter {
                            searchText.isEmpty || $0.name.localizedCaseInsensitiveContains(searchText)
                        },
                        onSelect: viewModel.selectMusic(music:),
                        onToggleFavorite: { viewModel.toggleFavorite(for: $0) },
                        isFavorite: { music in
                            viewModel.fetcher.favEfirs.contains { $0.name == music.name }
                        }
                    )
                    
                    if !viewModel.recentlyPlayed.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Recently Played")
                                .font(.headline)
                                .foregroundColor(.text_primary)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(viewModel.recentlyPlayed, id: \.id) { station in
                                        PlaylistV(
                                            name: station.name,
                                            coverImage: station.imageUrl,
                                            isFavorite: viewModel.fetcher.favEfirs.contains { $0.name == station.name },
                                            onFavoriteTap: { viewModel.toggleFavorite(for: station) }
                                        )
                                        .onTapGesture {
                                            viewModel.selectMusic(music: station)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    Spacer().frame(height: 120)
                }
            }
            
            HStack(spacing: 0) {
                Button(action: { viewModel.selectedTab = .radios }) {
                    Text("Radios")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(viewModel.selectedTab == .radios ? Color.white.opacity(0.2) : Color.clear)
                        .cornerRadius(20)
                        .foregroundColor(.text_primary)
                        .fontWeight(viewModel.selectedTab == .radios ? .bold : .regular)
                }
                Button(action: { viewModel.selectedTab = .favorites }) {
                    Text("Favorites")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(viewModel.selectedTab == .favorites ? Color.white.opacity(0.2) : Color.clear)
                        .cornerRadius(20)
                        .foregroundColor(.text_primary)
                        .fontWeight(viewModel.selectedTab == .favorites ? .bold : .regular)
                }
            }
            .padding()
            .background(Color.primary_color)
            .cornerRadius(24)
            .modifier(NeuShadow())
            .padding(.horizontal)
            .padding(.bottom, 15)
            .fullScreenCover(isPresented: $viewModel.displayPlayer) {
                if let model = viewModel.selectedMusic {
                    PlayerV(viewModel: PlayerVM(model: model), playlists: viewModel.playlists)
                }
            }
        }
        .fullScreenCover(isPresented: $searchTapped) {
            SearchView(viewModel: viewModel)
        }
    }
    
    struct HomePlaylistV: View {
        let playlists: [MusicM]
        let onSelect: (MusicM) -> Void
        let onToggleFavorite: (MusicM) -> Void
        let isFavorite: (MusicM) -> Bool
        
        var body: some View {
            LazyVStack(spacing: 24) {
                ForEach(playlists.indices, id: \.self) { i in
                    PlaylistV(
                        name: playlists[i].name,
                        coverImage: playlists[i].imageUrl,
                        isFavorite: isFavorite(playlists[i]),
                        onFavoriteTap: {
                            print("❤️ tapped:", playlists[i].name)
                            onToggleFavorite(playlists[i])
                        }
                    )
                    .onTapGesture {
                        onSelect(playlists[i])
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct SearchView: View {
    @ObservedObject var viewModel: HomeVM
    @Environment(\.presentationMode) var presentationMode
    @State private var searchText = ""
    
    var body: some View {
        VStack {
            HStack {
                TextField("Search stations...", text: $searchText)
                    .padding(10)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                Button("Cancel") { presentationMode.wrappedValue.dismiss() }
            }
            .padding()
            
            ScrollView {
                ForEach(viewModel.displayedList.filter {
                    searchText.isEmpty || $0.name.localizedCaseInsensitiveContains(searchText)
                }, id: \.id) { station in
                    PlaylistV(
                        name: station.name,
                        coverImage: station.imageUrl,
                        isFavorite: viewModel.fetcher.favEfirs.contains { $0.name == station.name },
                        onFavoriteTap: { viewModel.toggleFavorite(for: station) }
                    )
                    .onTapGesture {
                        viewModel.selectMusic(music: station)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .padding(.bottom, 12)
                }
            }
        }
        .background(Color.primary_color.ignoresSafeArea())
    }
}
