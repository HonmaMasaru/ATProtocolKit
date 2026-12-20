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

        /// 引用先のレコードは投稿以外の形式もあるため、内容をそのまま保持する。
        public struct Value: Codable, Sendable {
            private let fields: [String: JSONValue]

            public init(from decoder: Decoder) throws {
                fields = try [String: JSONValue](from: decoder)
            }

            public func encode(to encoder: Encoder) throws {
                try fields.encode(to: encoder)
            }

            /// レコードの種類 (`$type`。例: "app.bsky.feed.post")
            public var type: String? {
                guard case .string(let type) = fields["$type"] else { return nil }
                return type
            }

            /// 引用先が投稿 (`app.bsky.feed.post`) の場合はその内容。それ以外や読み込めない場合は nil
            public var post: app.bsky.feed.Post? {
                guard type == "app.bsky.feed.post" else { return nil }
                return try? decode(app.bsky.feed.Post.self)
            }

            /// 保持している内容を任意の型として読み込む
            public func decode<T: Decodable>(_ type: T.Type) throws -> T {
                try JSONDecoder().decode(T.self, from: JSONEncoder().encode(fields))
            }
        }
    }
}

// MARK: -

/// `app.bsky.embed.record#view` の `record` (ユニオン)
public enum RecordViewEmbed: Codable, Sendable {
    /// 未対応の引用先 (JSON 全体を保持する)
    case unsupported(UnknownEmbed)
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
            self = .unsupported(try UnknownEmbed(from: decoder))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .unsupported(let value):
            try value.encode(to: encoder)
        case .viewRecord(let data):
            try container.encode(`Type`.viewRecord, forKey: .type)
            try data.encode(to: encoder)
        case .viewNotFound(let data):
            try container.encode(`Type`.viewNotFound, forKey: .type)
            try data.encode(to: encoder)
        case .viewBlocked(let data):
            try container.encode(`Type`.viewBlocked, forKey: .type)
            try data.encode(to: encoder)
        case .viewDetached(let data):
            try container.encode(`Type`.viewDetached, forKey: .type)
            try data.encode(to: encoder)
        case .generatorView(let data):
            try container.encode(`Type`.generatorView, forKey: .type)
            try data.encode(to: encoder)
        case .listView(let data):
            try container.encode(`Type`.listView, forKey: .type)
            try data.encode(to: encoder)
        case .labelerView(let data):
            try container.encode(`Type`.labelerView, forKey: .type)
            try data.encode(to: encoder)
        case .starterPackViewBasic(let data):
            try container.encode(`Type`.starterPackViewBasic, forKey: .type)
            try data.encode(to: encoder)
        }
    }
}
