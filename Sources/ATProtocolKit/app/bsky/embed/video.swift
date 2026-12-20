//
//  video.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2026/12/20.
//

import Foundation

public extension app.bsky.embed {
    /// A video embedded in a Bluesky record (eg, a post).
    struct Video: Codable, Sendable {
        /// The mp4 video file. May be up to 100mb, formerly limited to 50mb.
        /// - Note: accept = video/mp4, maxSize = 100000000
        public let video: Blob
        /// - Note: maxLength = 20
        public let captions: [Caption]?
        /// Alt text description of the video, for accessibility.
        /// - Note: maxGraphemes = 1000, maxLength = 10000
        public let alt: String?
        public let aspectRatio: AspectRatio?

        public init(video: Blob, captions: [Caption]? = nil, alt: String? = nil, aspectRatio: AspectRatio? = nil) {
            self.video = video
            self.captions = captions
            self.alt = alt
            self.aspectRatio = aspectRatio
        }

        public struct Caption: Codable, Sendable {
            /// - Note: format = language
            public let lang: String
            /// - Note: accept = text/vtt, maxSize = 20000
            public let file: Blob

            public init(lang: String, file: Blob) {
                self.lang = lang
                self.file = file
            }
        }

        public struct View: Codable, Sendable {
            /// - Note: format = cid
            public let cid: String
            /// HLS プレイリスト (m3u8) の URL
            /// - Note: format = uri
            public let playlist: String
            /// - Note: format = uri
            public let thumbnail: String?
            /// - Note: maxGraphemes = 1000, maxLength = 10000
            public let alt: String?
            public let aspectRatio: AspectRatio?
            /// A hint to the client about how to present the video.
            /// - Note: knownValues = default, gif
            public let presentation: String?
        }

        public struct Blob: Codable, Sendable {
            public let type: String
            public let ref: BlobRef
            public let mimeType: String
            public let size: Int

            public init(ref: BlobRef, mimeType: String, size: Int) {
                self.type = "blob"
                self.ref = ref
                self.mimeType = mimeType
                self.size = size
            }

            /// `com.atproto.repo.uploadBlob` のレスポンスから生成する
            public init(_ blob: com.atproto.repo.Blob) {
                self.init(ref: .init(link: blob.ref.link), mimeType: blob.mimetype, size: blob.size)
            }

            private enum CodingKeys: String, CodingKey {
                case ref, mimeType, size
                case type = "$type"
            }
        }

        public struct BlobRef: Codable, Sendable {
            public let link: String

            public init(link: String) {
                self.link = link
            }

            private enum CodingKeys: String, CodingKey {
                case link = "$link"
            }
        }
    }

    /// width:height represents an aspect ratio. It may be approximate, and may not correspond to absolute dimensions in any given unit.
    struct AspectRatio: Codable, Sendable {
        /// - Note: minimum = 1
        public let width: Int
        /// - Note: minimum = 1
        public let height: Int

        public init(width: Int, height: Int) {
            self.width = width
            self.height = height
        }
    }
}
