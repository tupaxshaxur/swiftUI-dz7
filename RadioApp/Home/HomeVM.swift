//
//  HomeVM.swift
//  RadioApp
//  Created by B.RF Group on 03.11.2025.
//
import Foundation
import SwiftUI
import Combine

// MARK: - RadioFetcher
public class RadioFetcher: ObservableObject {
    static let shared = RadioFetcher()
    
    @Published var isLoading = true
    @Published var efirs = [MusicM]()
    @Published var favEfirs = [MusicM]()
    
    private let favouritesKey = "favourites"
    
    init() {
        load()
    }
    
    private func load() {
        isLoading = true
        guard let url = URL(string: "https://de1.api.radio-browser.info/json/stations/bycodec/aac?limit=60&order=clocktrend&hidebroken=true") else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            do {
                if let data = data {
                    let decodedLists = try JSONDecoder().decode([MusicM].self, from: data)
                    DispatchQueue.main.async {
                        self.efirs = decodedLists.filter {
                            !$0.name.isEmpty &&
                            $0.imageUrl.absoluteString != "https://i.postimg.cc/dVhrFLff/temp-Image-Ox-S6ie.avif"
                        }
                        self.isLoading = false
                        _ = self.getFavourites()
                    }
                } else {
                    DispatchQueue.main.async { self.isLoading = false }
                }
            } catch {
                DispatchQueue.main.async { self.isLoading = false }
            }
        }.resume()
    }
    
    func saveFavourites(_ favEfirs: [MusicM]) {
        let favStrArr = favEfirs.map({ $0.name })
        UserDefaults.standard.set(favStrArr, forKey: favouritesKey)
        UserDefaults.standard.synchronize()
    }
        
    private func getFavourites() -> [MusicM] {
        let favStrArr = UserDefaults.standard.array(forKey: favouritesKey) as? [String] ?? []
        let efirsStrArr = self.efirs.map({ $0.name })
        let newFavStrArr = favStrArr.filter { efirsStrArr.contains($0) }
        let newfavArr = efirs.filter { newFavStrArr.contains($0.name) }
        self.favEfirs = newfavArr
        return newfavArr
    }
    
    func favAdd(efir: MusicM) {
        if !favEfirs.contains(where: { $0.name == efir.name }) {
            favEfirs.append(efir)
            saveFavourites(favEfirs)
        }
    }

    func favDel(efir: MusicM) {
        favEfirs.removeAll { $0.name == efir.name }
        saveFavourites(favEfirs)
    }
}

// MARK: - HomeVM
enum HomeTab { case radios, favorites }

final class HomeVM: ObservableObject {
    @Published private(set) var headerStr = "Radios"
    @Published private(set) var playlists = [MusicM]()
    @Published private(set) var recentlyPlayed = [MusicM]()
    @Published private(set) var selectedMusic: MusicM? = nil
    @Published var displayPlayer = false
    @Published var selectedTab: HomeTab = .radios

    var fetcher = RadioFetcher.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.fetchPlaylist()
        }
        
        fetcher.$favEfirs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    private func fetchPlaylist() {
        playlists = fetcher.efirs
    }
    
    func selectMusic(music: MusicM) {
        selectedMusic = music
        displayPlayer = true

        if let existingIndex = recentlyPlayed.firstIndex(where: { $0.id == music.id }) {
            recentlyPlayed.remove(at: existingIndex)
        }
        recentlyPlayed.insert(music, at: 0)

        if recentlyPlayed.count > 10 {
            recentlyPlayed = Array(recentlyPlayed.prefix(10))
        }
    }
    
    var displayedList: [MusicM] {
        selectedTab == .favorites ? fetcher.favEfirs : fetcher.efirs
    }

    func toggleFavorite(for music: MusicM) {
        if fetcher.favEfirs.contains(where: { $0.name == music.name }) {
            fetcher.favDel(efir: music)
        } else {
            fetcher.favAdd(efir: music)
        }
        objectWillChange.send()
    }
}
