//
//  app.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2023/05/20.
//

import Foundation

public struct app: Sendable {
    public struct bsky: Sendable {
        public struct `actor`: Sendable {
            public struct defs: Sendable {}
        }
        public struct embed: Sendable {}
        public struct graph: Sendable {
            public struct defs: Sendable {}
        }
        public struct labeler: Sendable {
            public struct defs: Sendable {}
        }
        public struct feed: Sendable {
            public struct defs: Sendable {}
        }
        public struct richtext: Sendable {}
    }
}

// MARK: -

public extension app.bsky.embed {
    enum Embed: Codable, Sendable {
        case unsupported(UnknownEmbed)
        case images(app.bsky.embed.Images)
        case external(app.bsky.embed.External)
        case record(app.bsky.embed.Record)
        case recordWithMedia(app.bsky.embed.RecordWithMedia)
        case video(app.bsky.embed.Video)
        case gallery(app.bsky.embed.Gallery)

        case viewImages(app.bsky.embed.Images.View)
        case viewExternal(app.bsky.embed.External.View)
        case viewRecord(app.bsky.embed.Record.View)
        case viewRecordWithMedia(app.bsky.embed.RecordWithMedia.View)
        case viewVideo(app.bsky.embed.Video.View)
        case viewGallery(app.bsky.embed.Gallery.View)

        public enum `Type`: String, Codable, Sendable {
            case images = "app.bsky.embed.images"
            case external = "app.bsky.embed.external"
            case record = "app.bsky.embed.record"
            case recordWithMedia = "app.bsky.embed.recordWithMedia"
            case video = "app.bsky.embed.video"
            case gallery = "app.bsky.embed.gallery"

            case viewImages = "app.bsky.embed.images#view"
            case viewExternal = "app.bsky.embed.external#view"
            case viewRecord = "app.bsky.embed.record#view"
            case viewRecordWithMedia = "app.bsky.embed.recordWithMedia#view"
            case viewVideo = "app.bsky.embed.video#view"
            case viewGallery = "app.bsky.embed.gallery#view"
        }

        private enum CodingKeys: String, CodingKey {
            case type = "$type"
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let rawType = try container.decode(String.self, forKey: .type)
            // 未対応の埋め込みがあっても投稿本文とフィードの残りを読み込む。
            let type = `Type`(rawValue: rawType)
            switch type {
            case .images:
                let data = try app.bsky.embed.Images(from: decoder)
                self = .images(data)
            case .external:
                let data = try app.bsky.embed.External(from: decoder)
                self = .external(data)
            case .record:
                let data = try app.bsky.embed.Record(from: decoder)
                self = .record(data)
            case .recordWithMedia:
                let data = try app.bsky.embed.RecordWithMedia(from: decoder)
                self = .recordWithMedia(data)
            case .video:
                let data = try app.bsky.embed.Video(from: decoder)
                self = .video(data)
            case .gallery:
                let data = try app.bsky.embed.Gallery(from: decoder)
                self = .gallery(data)
            case .viewImages:
                let data = try app.bsky.embed.Images.View(from: decoder)
                self = .viewImages(data)
            case .viewExternal:
                let data = try app.bsky.embed.External.View(from: decoder)
                self = .viewExternal(data)
            case .viewRecord:
                let data = try app.bsky.embed.Record.View(from: decoder)
                self = .viewRecord(data)
            case .viewRecordWithMedia:
                let data = try app.bsky.embed.RecordWithMedia.View(from: decoder)
                self = .viewRecordWithMedia(data)
            case .viewVideo:
                let data = try app.bsky.embed.Video.View(from: decoder)
                self = .viewVideo(data)
            case .viewGallery:
                let data = try app.bsky.embed.Gallery.View(from: decoder)
                self = .viewGallery(data)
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
                try container.encode(`Type`.images, forKey: .type)
                try data.encode(to: encoder)
            case .external(let data):
                try container.encode(`Type`.external, forKey: .type)
                try data.encode(to: encoder)
            case .record(let data):
                try container.encode(`Type`.record, forKey: .type)
                try data.encode(to: encoder)
            case .recordWithMedia(let data):
                try container.encode(`Type`.recordWithMedia, forKey: .type)
                try data.encode(to: encoder)
            case .video(let data):
                try container.encode(`Type`.video, forKey: .type)
                try data.encode(to: encoder)
            case .gallery(let data):
                try container.encode(`Type`.gallery, forKey: .type)
                try data.encode(to: encoder)
            case .viewImages(let data):
                try container.encode(`Type`.viewImages, forKey: .type)
                try data.encode(to: encoder)
            case .viewExternal(let data):
                try container.encode(`Type`.viewExternal, forKey: .type)
                try data.encode(to: encoder)
            case .viewRecord(let data):
                try container.encode(`Type`.viewRecord, forKey: .type)
                try data.encode(to: encoder)
            case .viewRecordWithMedia(let data):
                try container.encode(`Type`.viewRecordWithMedia, forKey: .type)
                try data.encode(to: encoder)
            case .viewVideo(let data):
                try container.encode(`Type`.viewVideo, forKey: .type)
                try data.encode(to: encoder)
            case .viewGallery(let data):
                try container.encode(`Type`.viewGallery, forKey: .type)
                try data.encode(to: encoder)
            }
        }
    }
}
