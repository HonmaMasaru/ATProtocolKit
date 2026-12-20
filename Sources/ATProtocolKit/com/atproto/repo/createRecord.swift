//
//  createRecord.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2023/05/20.
//

import Foundation

public extension com.atproto.repo {

    struct createRecord: ATProtocolAPI, Sendable {
        /// Request
        public typealias APIRequest = Request
        /// Response
        public typealias APIResponse = Response

        /// ID
        public let id: String = "com.atproto.repo.createRecord"
        /// Type
        public let type: StructureType = .procedure
        /// Encoding
        public let encoding: String? = "application/json"
        /// Request
        public var request: Request

        /// Initialize
        /// - Parameters:
        ///   - repo: handle or DID of the repo
        ///   - rkey: key of the record
        ///   - validate: Validate the record
        ///   - record: record to create.
        ///   - swapCommit: cid
        public init(repo: String, rkey: String? = nil, validate: Bool? = nil, record: Record, swapCommit: String? = nil) {
            request = .init(repo: repo, rkey: rkey, validate: validate, record: record, swapCommit: swapCommit)
        }

        /// Initialize
        /// - Parameters:
        ///   - repo: handle or DID of the repo
        ///   - text: Text
        ///   - createdAt: Date
        ///   - embed: Embed
        public init(repo: String, text: String, createdAt: Date, embed: Embed? = nil) {
            let record = Record(text: text, createdAt: createdAt, embed: embed)
            self.init(repo: repo, record: record)
        }

        /// Create a new record.
        public struct Request: ATProtocolRequest, Sendable {
            /// The handle or DID of the repo.
            /// - Note: format = at-identifier
            public let repo: String

            /// The NSID of the record collection.
            /// - Note: format = nsid
            public let collection: String

            /// The key of the record.
            public let rkey: String?

            /// Validate the record?
            /// - Note: default = true
            public let validate: Bool?

            /// The record to create.
            public let record: Record

            /// Compare and swap with the previous commit by cid.
            /// - Note: format = cid
            public let swapCommit: String?

            /// Initialize
            /// - Parameters:
            ///   - repo: handle or DID of the repo
            ///   - rkey: key of the record
            ///   - validate: Validate the record
            ///   - record: record to create.
            ///   - swapCommit: cid
            init(repo: String, rkey: String? = nil, validate: Bool? = nil, record: Record, swapCommit: String? = nil) {
                self.repo = repo
                self.collection = "app.bsky.feed.post"
                self.rkey = rkey
                self.validate = validate
                self.record = record
                self.swapCommit = swapCommit
            }
        }

        /// Create a new record.
        public struct Response: ATProtocolResponse, Sendable {
            /// - Note: format = at-uri
            public let uri: String

            /// - Note: format = cid
            public let cid: String
        }
    }

    // MARK: -

    struct Record: Codable, Sendable {
        public let type: String = "app.bsky.feed.post"
        public let text: String
        public let createdAt: String
        public let embed: Embed?

        init(text: String, createdAt: Date, embed: Embed? = nil) {
            self.text = text
            self.createdAt = ISO8601DateFormatter().string(from: createdAt)
            self.embed = embed
        }

        private enum CodingKeys: String, CodingKey {
            case text, createdAt, embed
            case type = "$type"
        }
    }

    struct Embed: Codable, Sendable {
        public let type: String
        public let external: External?
        public let images: [com.atproto.repo.Image]?
        /// 動画埋め込み (app.bsky.embed.video) の項目
        public let video: app.bsky.embed.Video.Blob?
        public let captions: [app.bsky.embed.Video.Caption]?
        public let alt: String?
        public let aspectRatio: app.bsky.embed.AspectRatio?

        init(external: External? = nil, images: [com.atproto.repo.Image]? = nil) {
            self.type = "app.bsky.embed.images"
            self.external = external
            self.images = images
            self.video = nil
            self.captions = nil
            self.alt = nil
            self.aspectRatio = nil
        }

        /// 動画付き投稿の埋め込みを生成する
        /// - Parameter video: `com.atproto.repo.uploadBlob` でアップロードした動画を含む埋め込み
        public init(video: app.bsky.embed.Video) {
            self.type = "app.bsky.embed.video"
            self.external = nil
            self.images = nil
            self.video = video.video
            self.captions = video.captions
            self.alt = video.alt
            self.aspectRatio = video.aspectRatio
        }

        private enum CodingKeys: String, CodingKey {
            case external, images, video, captions, alt, aspectRatio
            case type = "$type"
        }
    }

    struct External: Codable, Sendable {
        public let uri: String
        public let title: String
        public let description: String
//        public let thumb: Data // "maxWidth": 1000, "maxHeight": 1000, "maxSize": 300000
    }

    struct Image: Codable, Sendable {
        public let cid: String // "maxWidth": 1000, "maxHeight": 1000, "maxSize": 300000
        public let mimeType: String
    }
}
