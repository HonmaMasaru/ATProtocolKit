//
//  labeler.defs.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2026/12/20.
//

import Foundation

public extension app.bsky.labeler.defs {
    /// ラベラー
    struct LabelerView: Codable, Sendable {
        /// format: at-uri
        public let uri: String

        /// format: cid
        public let cid: String

        public let creator: app.bsky.actor.defs.ProfileView

        public let likeCount: Int?

        public let viewer: LabelerViewerState?

        /// format: datetime
        public let indexedAt: String

        public let labels: [com.atproto.label.defs.Label]?
    }

    struct LabelerViewerState: Codable, Sendable {
        /// format: at-uri
        public let like: String?
    }
}
