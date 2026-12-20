//
//  defs.swift
//  ATProtocolKit
//
//  Created by Honma Masaru on 2023/05/20.
//

import Foundation

public extension app.bsky.actor.defs {
    struct ProfileViewBasic: Codable, Sendable {
        /// format: did
        public let did: String

        /// format: handle
        public let handle: String

        /// maxGraphemes: 64, maxLength: 640
        public let displayName: String?

        public let avatar: String?

        public let viewer: ViewerState?

        public let labels: [com.atproto.label.defs.Label]?
    }

    struct ProfileView: Codable, Sendable {
        /// format: did
        public let did: String

        /// format: handle
        public let handle: String

        /// maxGraphemes: 64, maxLength: 640
        public let displayName: String?

        /// maxGraphemes: 256, maxLength: 2560
        public let description: String?

        public let avatar: String?

        /// format: datetime
        public let indexedAt: String?

        public let viewerIfPresent: ViewerState?

        public var viewer: ViewerState { viewerIfPresent ?? ViewerState() }

        private enum CodingKeys: String, CodingKey {
            case did, handle, displayName, description, avatar, indexedAt, labels
            case viewerIfPresent = "viewer"
        }

        public let labels: [com.atproto.label.defs.Label]?
    }

    struct ProfileViewDetailed: Codable, Sendable {
        /// format: did
        public let did: String

        /// format: handle
        public let handle: String

        /// maxGraphemes: 64, maxLength: 640
        public let displayName: String?

        /// maxGraphemes: 256, maxLength: 2560
        public let description: String?

        public let avatar: String?

        public let banner: String?

        public let followersCount: Int?

        public let followsCount: Int?

        public let postsCount: Int?

        /// format: datetime
        public let indexedAt: String?

        public let viewer: ViewerState?

        public let labels: [com.atproto.label.defs.Label]?
    }

    struct ViewerState: Codable, Sendable {
        public let mutedIfPresent: Bool?
        public let blockedByIfPresent: Bool?

        public var muted: Bool { mutedIfPresent ?? false }
        public var blockedBy: Bool { blockedByIfPresent ?? false }

        private enum CodingKeys: String, CodingKey {
            case mutedIfPresent = "muted"
            case blockedByIfPresent = "blockedBy"
            case blocking, following, followedBy
        }

        fileprivate init() {
            mutedIfPresent = nil
            blockedByIfPresent = nil
            blocking = nil
            following = nil
            followedBy = nil
        }

        /// format: at-uri
        public let blocking: String?

        /// format: at-uri
        public let following: String?

        /// format: at-uri
        public let followedBy: String?
    }
}
