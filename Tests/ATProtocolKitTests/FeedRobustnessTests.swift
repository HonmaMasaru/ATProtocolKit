import Foundation
import Testing
@testable import ATProtocolKit

/// 一部の要素が想定外でもフィード全体の読み込みを止めないこと
struct FeedRobustnessTests {
    private let author = #"{ "did": "did:plc:abc", "handle": "alice.bsky.social" }"#

    private func postView(_ uri: String, extra: String = "") -> String {
        """
        { "uri": "\(uri)", "cid": "c", "author": \(author),
          "indexedAt": "2026-12-20T00:00:00Z"\(extra) }
        """
    }

    /// デコード → エンコード → デコードした結果を返す
    private func roundTrip<T: Codable>(_ type: T.Type, _ json: String) throws -> T {
        let original = try JSONDecoder().decode(T.self, from: Data(json.utf8))
        let data = try JSONEncoder().encode(original)
        return try JSONDecoder().decode(T.self, from: data)
    }

    @Test func decodeFeedReasons() throws {
        let feed = try roundTrip([app.bsky.feed.defs.FeedViewPost].self, """
        [
            { "post": \(postView("at://1")),
              "reason": { "$type": "app.bsky.feed.defs#reasonRepost", "by": \(author),
                          "indexedAt": "2026-12-20T00:00:00Z" } },
            { "post": \(postView("at://2")),
              "reason": { "$type": "app.bsky.feed.defs#reasonPin" } },
            { "post": \(postView("at://3")),
              "reason": { "$type": "app.bsky.feed.defs#reasonFuture", "x": 1 } },
            { "post": \(postView("at://4")) }
        ]
        """)
        #expect(feed.count == 4)
        #expect(feed[0].reason?.by.handle == "alice.bsky.social")
        guard case .pin = feed[1].feedReason else {
            Issue.record("reasonPin を読み込めていない")
            return
        }
        #expect(feed[1].reason == nil)
        guard case .unsupported(let unknown) = feed[2].feedReason else {
            Issue.record("未知の reason が unsupported になっていない")
            return
        }
        #expect(unknown.type == "app.bsky.feed.defs#reasonFuture")
        #expect(feed[3].feedReason == nil)
    }

    @Test func feedUnionsRequireType() {
        let reason = """
        { "by": \(author), "indexedAt": "2026-12-20T00:00:00Z" }
        """
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(app.bsky.feed.defs.Reason.self, from: Data(reason.utf8))
        }
        let post = Data(postView("at://parent").utf8)
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(app.bsky.feed.defs.ReplyRefPost.self, from: post)
        }
    }

    @Test func decodeReplyRefVariants() throws {
        let feed = try roundTrip([app.bsky.feed.defs.FeedViewPost].self, """
        [
            { "post": \(postView("at://reply1")),
              "reply": {
                "root": { "$type": "app.bsky.feed.defs#notFoundPost", "uri": "at://root", "notFound": true },
                "parent": { "$type": "app.bsky.feed.defs#blockedPost", "uri": "at://parent", "blocked": true,
                            "author": { "did": "did:plc:b", "viewer": { "blocking": "at://block" } } } } },
            { "post": \(postView("at://reply2")),
              "reply": {
                "root": \(postView("at://root2", extra: #", "$type": "app.bsky.feed.defs#postView""#)),
                "parent": { "$type": "app.bsky.feed.defs#futurePost", "uri": "at://p" },
                "grandparentAuthor": \(author) } }
        ]
        """)
        #expect(feed.count == 2)

        let first = try #require(feed[0].reply)
        guard case .notFound(let root) = first.root, case .blocked(let parent) = first.parent else {
            Issue.record("削除済み・ブロックの返信先を読み込めていない: \(first)")
            return
        }
        #expect(root.uri == "at://root")
        #expect(parent.author?.viewer?.blocking == "at://block")

        let second = try #require(feed[1].reply)
        #expect(second.root.postView?.uri == "at://root2")
        guard case .unsupported(let unknown) = second.parent else {
            Issue.record("未知の返信先が unsupported になっていない")
            return
        }
        #expect(unknown.type == "app.bsky.feed.defs#futurePost")
        #expect(second.grandparentAuthor?.handle == "alice.bsky.social")
    }

    @Test func decodeGalleryWithoutAspectRatio() throws {
        let embed = try roundTrip(app.bsky.embed.Embed.self, """
        { "$type": "app.bsky.embed.gallery#view",
          "items": [ { "$type": "app.bsky.embed.gallery#viewImage",
                       "thumbnail": "t", "fullsize": "f", "alt": "" } ] }
        """)
        guard case .viewGallery(let view) = embed, case .image(let image) = view.items.first else {
            Issue.record("aspectRatio のないギャラリーを読み込めていない: \(embed)")
            return
        }
        #expect(image.aspectRatio == nil)
    }

    @Test func readQuotedPostValue() throws {
        let view = try roundTrip(app.bsky.embed.Record.View.self, """
        { "record": { "$type": "app.bsky.embed.record#viewRecord",
                      "uri": "at://q", "cid": "c", "author": \(author),
                      "value": { "$type": "app.bsky.feed.post", "text": "quoted",
                                 "createdAt": "2026-12-20T00:00:00Z" },
                      "indexedAt": "2026-12-20T00:00:00Z" } }
        """)
        guard case .viewRecord(let record) = view.record else {
            Issue.record("viewRecord として読み込めていない")
            return
        }
        #expect(record.value?.type == "app.bsky.feed.post")
        #expect(record.value?.post?.text == "quoted")
    }

    @Test(arguments: ["example.org:abc", ""])
    func fileUploadRejectsInvalidHost(_ host: String) {
        #expect(throws: URLError(.badURL)) {
            _ = try com.atproto.repo.uploadBlob.makeFileUploadRequest(
                fileURL: URL(fileURLWithPath: "/tmp/video.mp4"), mimeType: "video/mp4",
                host: host, accessJwt: nil, header: [:]
            )
        }
    }

    @Test func fileUploadRequestStreamsBody() throws {
        let fileURL = URL(fileURLWithPath: "/tmp/video.mp4")
        let (_, request) = try com.atproto.repo.uploadBlob.makeFileUploadRequest(
            fileURL: fileURL, mimeType: "video/mp4", host: "example.com", accessJwt: "jwt", header: [:]
        )
        #expect(request.httpMethod == "POST")
        #expect(request.url?.absoluteString == "https://example.com/xrpc/com.atproto.repo.uploadBlob")
        #expect(request.httpBody == nil)
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "video/mp4")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer jwt")

        #expect(throws: URLError.self) {
            _ = try com.atproto.repo.uploadBlob.makeFileUploadRequest(
                fileURL: URL(string: "https://example.com/video.mp4")!, mimeType: "video/mp4",
                host: "example.com", accessJwt: nil, header: [:]
            )
        }
    }
}
