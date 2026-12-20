//
//  graph.defs.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2026/12/20.
//

import Foundation

public extension app.bsky.graph.defs {
    /// リスト
    struct ListView: Codable, Sendable {
        /// format: at-uri
        public let uri: String

        /// format: cid
        public let cid: String

        public let creator: app.bsky.actor.defs.ProfileView

        public let name: String

        /// knownValues: app.bsky.graph.defs#modlist, app.bsky.graph.defs#curatelist, app.bsky.graph.defs#referencelist
        public let purpose: String

        public let description: String?

        /// format: uri
        public let avatar: String?

        public let listItemCount: Int?

        public let labels: [com.atproto.label.defs.Label]?

        public let viewer: ListViewerState?

        /// format: datetime
        public let indexedAt: String
    }

    struct ListViewerState: Codable, Sendable {
        public let muted: Bool?

        /// format: at-uri
        public let blocked: String?
    }

    /// スターターパック
    struct StarterPackViewBasic: Codable, Sendable {
        /// format: at-uri
        public let uri: String

        /// format: cid
        public let cid: String

        public let record: StarterPackRecord?

        public let creator: app.bsky.actor.defs.ProfileViewBasic

        public let listItemCount: Int?

        public let joinedWeekCount: Int?

        public let joinedAllTimeCount: Int?

        public let labels: [com.atproto.label.defs.Label]?

        /// format: datetime
        public let indexedAt: String
    }

    /// `app.bsky.graph.starterpack` レコードの表示に使う項目
    struct StarterPackRecord: Codable, Sendable {
        public let name: String?

        public let description: String?

        /// format: datetime
        public let createdAt: String?
    }
}
