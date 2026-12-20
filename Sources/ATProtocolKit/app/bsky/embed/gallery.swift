//
//  gallery.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2026/12/20.
//

import Foundation

public extension app.bsky.embed {
    /// An assortment of media embedded in a Bluesky record (eg, a post).
    struct Gallery: Codable, Sendable {
        /// - Note: maxLength = 20
        public let items: [Item]

        /// ギャラリーの項目 (`#image` のユニオン)
        public enum Item: Codable, Sendable {
            /// 未対応の項目 ($type を保持する)
            case unsupported(String)
            case image(Image)

            public enum `Type`: String, Codable, Sendable {
                case image = "app.bsky.embed.gallery#image"
            }

            private enum CodingKeys: String, CodingKey {
                case type = "$type"
            }

            public init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                let rawType = try container.decode(String.self, forKey: .type)
                switch `Type`(rawValue: rawType) {
                case .image:
                    self = .image(try Image(from: decoder))
                case .none:
                    self = .unsupported(rawType)
                }
            }

            public func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                switch self {
                case .unsupported(let type):
                    let context = EncodingError.Context(
                        codingPath: encoder.codingPath,
                        debugDescription: "Cannot encode unsupported gallery item: \(type)"
                    )
                    throw EncodingError.invalidValue(self, context)
                case .image(let data):
                    try container.encode(`Type`.image, forKey: .type)
                    try data.encode(to: encoder)
                }
            }
        }

        public struct Image: Codable, Sendable {
            /// - Note: accept = image/*, maxSize = 2000000
            public let image: Video.Blob
            /// Alt text description of the image, for accessibility.
            public let alt: String
            public let aspectRatio: AspectRatio
        }

        public struct View: Codable, Sendable {
            public let items: [ViewItem]
        }

        /// ギャラリーの表示用項目 (`#viewImage` のユニオン)
        public enum ViewItem: Codable, Sendable {
            /// 未対応の項目 ($type を保持する)
            case unsupported(String)
            case image(ViewImage)

            public enum `Type`: String, Codable, Sendable {
                case image = "app.bsky.embed.gallery#viewImage"
            }

            private enum CodingKeys: String, CodingKey {
                case type = "$type"
            }

            public init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                let rawType = try container.decode(String.self, forKey: .type)
                switch `Type`(rawValue: rawType) {
                case .image:
                    self = .image(try ViewImage(from: decoder))
                case .none:
                    self = .unsupported(rawType)
                }
            }

            public func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                switch self {
                case .unsupported(let type):
                    let context = EncodingError.Context(
                        codingPath: encoder.codingPath,
                        debugDescription: "Cannot encode unsupported gallery item: \(type)"
                    )
                    throw EncodingError.invalidValue(self, context)
                case .image(let data):
                    try container.encode(`Type`.image, forKey: .type)
                    try data.encode(to: encoder)
                }
            }
        }

        public struct ViewImage: Codable, Sendable {
            /// - Note: format = uri
            public let thumbnail: String
            /// - Note: format = uri
            public let fullsize: String
            public let alt: String
            public let aspectRatio: AspectRatio
        }
    }
}
