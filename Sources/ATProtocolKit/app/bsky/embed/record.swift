//
//  record.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2023/05/20.
//

import Foundation

public extension app.bsky.embed {
    /// A representation of a record embedded in another form of content
    struct Record: Codable, Sendable {
        public let record: com.atproto.repo.StrongRef

        public struct View: Codable, Sendable {
            /// 引用先 (投稿・削除済み・ブロック・フィード・リストなど)
            public let record: RecordViewEmbed
        }

        public struct ViewRecord: Codable, Sendable {
            /// format: at-uri
            public let uri: String
            /// format: cid
            public let cid: String
            public let author: app.bsky.actor.defs.ProfileViewBasic?
            public let value: Value?
            public let labels: [com.atproto.label.defs.Label]?
            public let replyCount: Int?
            public let repostCount: Int?
            public let likeCount: Int?
            public let quoteCount: Int?
            public let embeds: [Embed]?
            /// format: datetime
            public let indexedAt: String?
        }

        public struct ViewNotFound: Codable, Sendable {
            /// format: at-uri
            public let uri: String
            /// const: true
            public let notFound: Bool?
        }

        public struct ViewBlocked: Codable, Sendable {
            /// format: at-uri
            public let uri: String
            /// const: true
            public let blocked: Bool?
            public let author: app.bsky.feed.defs.BlockedAuthor?
        }

        /// 引用元の投稿者によって引用が外された投稿
        public struct ViewDetached: Codable, Sendable {
            /// format: at-uri
            public let uri: String
            /// const: true
            public let detached: Bool?
        }

        // TODO: 作業
        public struct Value: Codable, Sendable {
        }
    }
}

// MARK: -

/// `app.bsky.embed.record#view` の `record` (ユニオン)
public enum RecordViewEmbed: Codable, Sendable {
    /// 未対応の引用先 ($type を保持する)
    case unsupported(String)
    case viewRecord(app.bsky.embed.Record.ViewRecord)
    case viewNotFound(app.bsky.embed.Record.ViewNotFound)
    case viewBlocked(app.bsky.embed.Record.ViewBlocked)
    case viewDetached(app.bsky.embed.Record.ViewDetached)
    case generatorView(app.bsky.feed.defs.GeneratorView)
    case listView(app.bsky.graph.defs.ListView)
    case labelerView(app.bsky.labeler.defs.LabelerView)
    case starterPackViewBasic(app.bsky.graph.defs.StarterPackViewBasic)

    public enum `Type`: String, Codable, Sendable {
        case viewRecord = "app.bsky.embed.record#viewRecord"
        case viewNotFound = "app.bsky.embed.record#viewNotFound"
        case viewBlocked = "app.bsky.embed.record#viewBlocked"
        case viewDetached = "app.bsky.embed.record#viewDetached"
        case generatorView = "app.bsky.feed.defs#generatorView"
        case listView = "app.bsky.graph.defs#listView"
        case labelerView = "app.bsky.labeler.defs#labelerView"
        case starterPackViewBasic = "app.bsky.graph.defs#starterPackViewBasic"
    }

    private enum CodingKeys: String, CodingKey {
        case type = "$type"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let rawType = try container.decode(String.self, forKey: .type)
        // 未対応の引用先があってもフィードの残りを読み込む。
        switch `Type`(rawValue: rawType) {
        case .viewRecord:
            self = .viewRecord(try app.bsky.embed.Record.ViewRecord(from: decoder))
        case .viewNotFound:
            self = .viewNotFound(try app.bsky.embed.Record.ViewNotFound(from: decoder))
        case .viewBlocked:
            self = .viewBlocked(try app.bsky.embed.Record.ViewBlocked(from: decoder))
        case .viewDetached:
            self = .viewDetached(try app.bsky.embed.Record.ViewDetached(from: decoder))
        case .generatorView:
            self = .generatorView(try app.bsky.feed.defs.GeneratorView(from: decoder))
        case .listView:
            self = .listView(try app.bsky.graph.defs.ListView(from: decoder))
        case .labelerView:
            self = .labelerView(try app.bsky.labeler.defs.LabelerView(from: decoder))
        case .starterPackViewBasic:
            self = .starterPackViewBasic(try app.bsky.graph.defs.StarterPackViewBasic(from: decoder))
        case .none:
            self = .unsupported(rawType)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .unsupported(let type):
            let context = EncodingError.Context(
                codingPath: encoder.codingPath,
                debugDescription: "Cannot encode unsupported record view: \(type)"
            )
            throw EncodingError.invalidValue(self, context)
        case .viewRecord(let data):
            try data.encode(to: encoder)
        case .viewNotFound(let data):
            try data.encode(to: encoder)
        case .viewBlocked(let data):
            try data.encode(to: encoder)
        case .viewDetached(let data):
            try data.encode(to: encoder)
        case .generatorView(let data):
            try data.encode(to: encoder)
        case .listView(let data):
            try data.encode(to: encoder)
        case .labelerView(let data):
            try data.encode(to: encoder)
        case .starterPackViewBasic(let data):
            try data.encode(to: encoder)
        }
    }
}
