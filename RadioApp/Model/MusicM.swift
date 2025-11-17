import SwiftUI

struct MusicM: Codable, Identifiable, Equatable {
    // MARK: - Properties
    var id: String { streamUrl.absoluteString } 
    
    let name: String
    let imageUrl: URL
    let streamUrl: URL
    var isFavorite: Bool = false
    
    let randomColor = Color(
        red: .random(in: 0...1),
        green: .random(in: 0...1),
        blue: .random(in: 0...1)
    )

    enum CodingKeys: String, CodingKey {
        case name
        case streamUrl = "url"
        case imageUrl = "favicon"
    }
    
    init(name: String, imageURL: URL, streamUrl: URL) {
        self.name = name
        self.imageUrl = imageURL
        self.streamUrl = streamUrl
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        
        let streamString = try container.decode(String.self, forKey: .streamUrl)
        self.streamUrl = URL(string: streamString) ?? URL(string: "https://example.com/stream")!
        
        let imageUrlString = try container.decode(String.self, forKey: .imageUrl)
        self.imageUrl = URL(string: imageUrlString) ?? URL(string: "https://i.postimg.cc/dVhrFLff/temp-Image-Ox-S6ie.avif")!
    }
}
