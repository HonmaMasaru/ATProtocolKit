//
//  uploadBlob.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2023/05/20.
//

import Foundation

public extension com.atproto.repo {

    struct uploadBlob: ATProtocolAPI, Sendable {
        /// Request
        public typealias APIRequest = Request
        /// Response
        public typealias APIResponse = Response

        /// ID
        public let id: String = "com.atproto.repo.uploadBlob"
        /// Type
        public let type: StructureType = .procedure
        /// Encoding
        public let encoding: String?
        /// Request
        public var request: Request

        /// Initialize
        /// - Parameters:
        ///   - data: Data
        ///   - mimeType: MIME type of the data (eg, "image/jpeg", "video/mp4")
        public init(data: Data, mimeType: String = "*/*") {
            request = .init(data: data)
            encoding = mimeType
        }

        /// Upload a new blob to be added to repo in a later request.
        public struct Request: ATProtocolRawDataRequest, Sendable {
            /// Data
            public let data: Data
        }

        public struct Response: ATProtocolResponse, Sendable {
            public let blob: Blob
        }
    }

    struct Blob: Codable, Sendable {
        public let mimetype: String
        public let size: Int
        public let type: String
        public let ref: Ref

        private enum CodingKeys: String, CodingKey {
            case size, ref
            case mimetype = "mimeType"
            case type = "$type"
        }
    }

    struct Ref: Codable, Sendable {
        public let link: String

        private enum CodingKeys: String, CodingKey {
            case link = "$link"
        }
    }
}
