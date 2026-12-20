//
//  recordWithMedia.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2023/05/20.
//

import Foundation

public extension app.bsky.embed {
    /// A representation of a record embedded in another form of content, alongside other compatible embeds
    struct RecordWithMedia: Codable, Sendable {
        public let record: app.bsky.embed.Record
        public let media: Media

        public struct View: Codable, Sendable {
            public let record: app.bsky.embed.Record.View
            public let media: ViewMedia
        }
    }
}

// MARK: -

public enum Media: Codable, Sendable {
    /// 未対応のメディア (JSON 全体を保持する)
    case unsupported(UnknownEmbed)
    case images(app.bsky.embed.Images)
    case video(app.bsky.embed.Video)
    case gallery(app.bsky.embed.Gallery)
    case external(app.bsky.embed.External)

    public enum `Type`: String, Codable, Sendable {
        case image = "app.bsky.embed.images"
        case video = "app.bsky.embed.video"
        case gallery = "app.bsky.embed.gallery"
        case external = "app.bsky.embed.external"
    }

    private enum CodingKeys: String, CodingKey {
        case type = "$type"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let rawType = try container.decode(String.self, forKey: .type)
        // 未対応のメディアがあってもフィードの残りを読み込む。
        switch `Type`(rawValue: rawType) {
        case .image:
            let data = try app.bsky.embed.Images(from: decoder)
            self = .images(data)
        case .video:
            let data = try app.bsky.embed.Video(from: decoder)
            self = .video(data)
        case .gallery:
            let data = try app.bsky.embed.Gallery(from: decoder)
            self = .gallery(data)
        case .external:
            let data = try app.bsky.embed.External(from: decoder)
            self = .external(data)
        case .none:
            self = .unsupported(try UnknownEmbed(from: decoder))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .unsupported(let value):
            try value.encode(to: encoder)
        case .images(let data):
            try container.encode(`Type`.image, forKey: .type)
            try data.encode(to: encoder)
        case .video(let data):
            try container.encode(`Type`.video, forKey: .type)
            try data.encode(to: encoder)
        case .gallery(let data):
            try container.encode(`Type`.gallery, forKey: .type)
            try data.encode(to: encoder)
        case .external(let data):
            try container.encode(`Type`.external, forKey: .type)
            try data.encode(to: encoder)
        }
    }
}

// MARK: -

public enum ViewMedia: Codable, Sendable {
    /// 未対応のメディア (JSON 全体を保持する)
    case unsupported(UnknownEmbed)
    case images(app.bsky.embed.Images.View)
    case video(app.bsky.embed.Video.View)
    case gallery(app.bsky.embed.Gallery.View)
    case external(app.bsky.embed.External.View)

    public enum `Type`: String, Codable, Sendable {
        case image = "app.bsky.embed.images#view"
        case video = "app.bsky.embed.video#view"
        case gallery = "app.bsky.embed.gallery#view"
        case external = "app.bsky.embed.external#view"
    }

    private enum CodingKeys: String, CodingKey {
        case images, external
        case type = "$type"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let rawType = try container.decode(String.self, forKey: .type)
        // 未対応のメディアがあってもフィードの残りを読み込む。
        switch `Type`(rawValue: rawType) {
        case .image:
            let data = try app.bsky.embed.Images.View(from: decoder)
            self = .images(data)
        case .video:
            let data = try app.bsky.embed.Video.View(from: decoder)
            self = .video(data)
        case .gallery:
            let data = try app.bsky.embed.Gallery.View(from: decoder)
            self = .gallery(data)
        case .external:
            let data = try app.bsky.embed.External.View(from: decoder)
            self = .external(data)
        case .none:
            self = .unsupported(try UnknownEmbed(from: decoder))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .unsupported(let value):
            try value.encode(to: encoder)
        case .images(let data):
            try container.encode(`Type`.image, forKey: .type)
            try data.encode(to: encoder)
        case .video(let data):
            try container.encode(`Type`.video, forKey: .type)
            try data.encode(to: encoder)
        case .gallery(let data):
            try container.encode(`Type`.gallery, forKey: .type)
            try data.encode(to: encoder)
        case .external(let data):
            try container.encode(`Type`.external, forKey: .type)
            try data.encode(to: encoder)
        }
    }
}
