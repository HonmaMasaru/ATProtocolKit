//
//  defs.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2023/05/20.
//

import Foundation

public extension app.bsky.feed.defs {
    struct PostView: Codable, Sendable {
        /// format: at-uri
        public let uri: String

        /// format: cid
        public let cid: String

        public let author: app.bsky.actor.defs.ProfileViewBasic

        /// type: unknown
        public let record: app.bsky.feed.Post?

        @available(*, deprecated, message: "Use record?.facets")
        public var facets: [app.bsky.richtext.Facet]? { record?.facets }

        public let embed: app.bsky.embed.Embed?

        public let replyCount: Int?

        public let repostCount: Int?

        public let likeCount: Int?

        /// format: datetime
        public let indexedAt: String

        public let viewer: ViewerState?

        public let labels: [com.atproto.label.defs.Label]?
    }

    struct ViewerState: Codable, Sendable {
        /// format: at-uri
        public let repost: String?

        /// format: at-uri
        public let like: String?
    }

    struct FeedViewPost: Codable, Sendable {
        public let post: PostView
        public let reply: ReplyRef?
        /// フィードに表示されている理由 (リポスト・固定など)
        public let feedReason: Reason?

        /// リポストによって表示されている場合はその情報。固定投稿など他の理由の場合は nil
        public var reason: ReasonRepost? {
            guard case .repost(let repost) = feedReason else { return nil }
            return repost
        }

        private enum CodingKeys: String, CodingKey {
            case post, reply
            case feedReason = "reason"
        }
    }

    struct ReplyRef: Codable, Sendable {
        /// スレッドの起点 (投稿・削除済み・ブロックのいずれか)
        public let root: ReplyRefPost
        /// 返信先 (投稿・削除済み・ブロックのいずれか)
        public let parent: ReplyRefPost
        /// 返信先の投稿者が返信していた相手
        public let grandparentAuthor: app.bsky.actor.defs.ProfileViewBasic?
    }

    struct ReasonRepost: Codable, Sendable {
        public let by: app.bsky.actor.defs.ProfileViewBasic

        /// format: at-uri
        public let uri: String?

        /// format: cid
        public let cid: String?

        /// format: datetime
        public let indexedAt: String
    }

    /// 固定された投稿であることを示す
    struct ReasonPin: Codable, Sendable {
    }

    /// `#feedViewPost` の `reason` (ユニオン)
    enum Reason: Codable, Sendable {
        /// 未対応の理由 (JSON 全体を保持する)
        case unsupported(UnknownEmbed)
        case repost(ReasonRepost)
        case pin(ReasonPin)

        public enum `Type`: String, Codable, Sendable {
            case repost = "app.bsky.feed.defs#reasonRepost"
            case pin = "app.bsky.feed.defs#reasonPin"
        }

        private enum CodingKeys: String, CodingKey {
            case type = "$type"
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let rawType = try container.decode(String.self, forKey: .type)
            // 未対応の理由があってもフィードの残りを読み込む。
            switch `Type`(rawValue: rawType) {
            case .repost:
                self = .repost(try ReasonRepost(from: decoder))
            case .pin:
                self = .pin(try ReasonPin(from: decoder))
            case .none:
                self = .unsupported(try UnknownEmbed(from: decoder))
            }
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            switch self {
            case .unsupported(let value):
                try value.encode(to: encoder)
            case .repost(let data):
                try container.encode(`Type`.repost, forKey: .type)
                try data.encode(to: encoder)
            case .pin(let data):
                try container.encode(`Type`.pin, forKey: .type)
                try data.encode(to: encoder)
            }
        }
    }

    /// `#replyRef` の `root` / `parent` (ユニオン)
    enum ReplyRefPost: Codable, Sendable {
        /// 未対応の要素 (JSON 全体を保持する)
        case unsupported(UnknownEmbed)
        case post(PostView)
        case notFound(NotFoundPost)
        case blocked(BlockedPost)

        public enum `Type`: String, Codable, Sendable {
            case post = "app.bsky.feed.defs#postView"
            case notFound = "app.bsky.feed.defs#notFoundPost"
            case blocked = "app.bsky.feed.defs#blockedPost"
        }

        private enum CodingKeys: String, CodingKey {
            case type = "$type"
        }

        /// 投稿の場合はその内容。削除済み・ブロックなどの場合は nil
        public var postView: PostView? {
            guard case .post(let post) = self else { return nil }
            return post
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let rawType = try container.decode(String.self, forKey: .type)
            // 削除済み・ブロック・未対応の要素があってもフィードの残りを読み込む。
            switch `Type`(rawValue: rawType) {
            case .post:
                self = .post(try PostView(from: decoder))
            case .notFound:
                self = .notFound(try NotFoundPost(from: decoder))
            case .blocked:
                self = .blocked(try BlockedPost(from: decoder))
            case .none:
                self = .unsupported(try UnknownEmbed(from: decoder))
            }
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            switch self {
            case .unsupported(let value):
                try value.encode(to: encoder)
            case .post(let data):
                try container.encode(`Type`.post, forKey: .type)
                try data.encode(to: encoder)
            case .notFound(let data):
                try container.encode(`Type`.notFound, forKey: .type)
                try data.encode(to: encoder)
            case .blocked(let data):
                try container.encode(`Type`.blocked, forKey: .type)
                try data.encode(to: encoder)
            }
        }
    }

    struct ThreadViewPost: Codable, Sendable {
        public let post: PostView
        public let parent: [PostType]?
        public let replies: [PostType]
    }

    struct NotFoundPost: Codable, Sendable {
        /// format: at-uri
        public let uri: String

        /// const: true
        public let notFound: Bool
    }

    struct BlockedPost: Codable, Sendable {
        /// format: at-uri
        public let uri: String

        /// const: true
        public let blocked: Bool

        public let author: BlockedAuthor?
    }
}

// MARK: -

public enum PostType: Codable, Sendable {
    case threadViewPost(app.bsky.feed.defs.ThreadViewPost)
    case notFoundPost(app.bsky.feed.defs.NotFoundPost)
    case blockedPost(app.bsky.feed.defs.BlockedPost)

    private enum CodingKeys: String, CodingKey {
        case threadViewPost, notFoundPost, blockedPost
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if container.contains(.threadViewPost) {
            self = .threadViewPost(try app.bsky.feed.defs.ThreadViewPost(from: decoder))
        }
        if container.contains(.notFoundPost) {
            self = .notFoundPost(try app.bsky.feed.defs.NotFoundPost(from: decoder))
        }
        if container.contains(.blockedPost) {
            self = .blockedPost(try app.bsky.feed.defs.BlockedPost(from: decoder))
        }
        let error = DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Unexpected type encountered for Resource.")
        throw DecodingError.typeMismatch(PostType.self, error)
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .threadViewPost(let data):
            try data.encode(to: encoder)
        case .notFoundPost(let data):
            try data.encode(to: encoder)
        case .blockedPost(let data):
            try data.encode(to: encoder)
        }
    }
}

// MARK: -

public extension app.bsky.feed.defs {
    /// ブロック関係にある投稿者
    struct BlockedAuthor: Codable, Sendable {
        /// format: did
        public let did: String

        public let viewer: app.bsky.actor.defs.ViewerState?
    }

    /// カスタムフィード
    struct GeneratorView: Codable, Sendable {
        /// format: at-uri
        public let uri: String

        /// format: cid
        public let cid: String

        /// format: did
        public let did: String

        public let creator: app.bsky.actor.defs.ProfileView

        public let displayName: String

        public let description: String?

        /// format: uri
        public let avatar: String?

        public let likeCount: Int?

        public let acceptsInteractions: Bool?

        public let labels: [com.atproto.label.defs.Label]?

        public let viewer: GeneratorViewerState?

        /// knownValues: app.bsky.feed.defs#contentModeUnspecified, app.bsky.feed.defs#contentModeVideo
        public let contentMode: String?

        /// format: datetime
        public let indexedAt: String
    }

    struct GeneratorViewerState: Codable, Sendable {
        /// format: at-uri
        public let like: String?
    }
}
