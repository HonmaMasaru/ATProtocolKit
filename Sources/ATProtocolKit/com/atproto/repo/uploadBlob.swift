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

// MARK: -

public extension com.atproto.repo.uploadBlob {
    /// ファイルを直接ストリーミングしてアップロードする。
    /// 動画など大きなデータを `Data` としてメモリに読み込まずに送信できる。
    /// - Parameters:
    ///   - fileURL: アップロードするローカルファイルの URL
    ///   - mimeType: MIME type of the file (eg, "video/mp4")
    static func upload(
        fileURL: URL,
        mimeType: String,
        host: String = "bsky.social",
        accessJwt: String? = nil,
        header: [String: String] = [:]
    ) async throws -> Response {
        let (api, urlRequest) = try makeFileUploadRequest(
            fileURL: fileURL, mimeType: mimeType, host: host, accessJwt: accessJwt, header: header
        )
        let (data, response) = try await URLSession.shared.upload(for: urlRequest, fromFile: fileURL)
        return try api.decodeResponse(data: data, response: response)
    }

    internal static func makeFileUploadRequest(
        fileURL: URL,
        mimeType: String,
        host: String,
        accessJwt: String?,
        header: [String: String]
    ) throws -> (Self, URLRequest) {
        guard fileURL.isFileURL else { throw URLError(.unsupportedURL) }
        let api = Self(data: Data(), mimeType: mimeType)
        var urlRequest = try api.makeURLRequest(host: host, accessJwt: accessJwt, header: header)
        // 本文は upload(for:fromFile:) がファイルから送信する
        urlRequest.httpBody = nil
        return (api, urlRequest)
    }
}
