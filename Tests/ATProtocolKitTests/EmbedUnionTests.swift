import Foundation
import Testing
@testable import ATProtocolKit

/// フィードに現れる埋め込みのユニオンがすべて読み込めること
struct EmbedUnionTests {
    private let author = """
    { "did": "did:plc:abc", "handle": "alice.bsky.social",
      "viewer": { "muted": false, "blockedBy": false } }
    """

    private func decode<T: Codable>(_ type: T.Type, _ json: String) throws -> T {
        let original = try JSONDecoder().decode(T.self, from: Data(json.utf8))
        let data = try JSONEncoder().encode(original)
        return try JSONDecoder().decode(T.self, from: data)
    }

    @Test func decodeGalleryView() throws {
        let embed = try decode(app.bsky.embed.Embed.self, """
        { "$type": "app.bsky.embed.gallery#view",
          "items": [
            { "$type": "app.bsky.embed.gallery#viewImage",
              "thumbnail": "https://cdn.bsky.app/thumb.jpg", "fullsize": "https://cdn.bsky.app/full.jpg",
              "alt": "", "aspectRatio": { "width": 4, "height": 3 } },
            { "$type": "app.bsky.embed.gallery#viewFuture" }
          ] }
        """)
        guard case .viewGallery(let view) = embed else {
            Issue.record("viewGallery としてデコードされていない: \(embed)")
            return
        }
        #expect(view.items.count == 2)
        guard case .image(let image) = view.items[0] else {
            Issue.record("画像を読み込めていない")
            return
        }
        #expect(image.fullsize.hasSuffix("full.jpg"))
        guard case .unsupported(let item) = view.items[1] else {
            Issue.record("未知の項目が unsupported になっていない")
            return
        }
        #expect(item.type == "app.bsky.embed.gallery#viewFuture")
    }

    @Test func decodeGalleryRecord() throws {
        let embed = try decode(app.bsky.embed.Embed.self, """
        { "$type": "app.bsky.embed.gallery",
          "items": [
            { "$type": "app.bsky.embed.gallery#image",
              "image": { "$type": "blob", "ref": { "$link": "bafkreiimg" }, "mimeType": "image/jpeg", "size": 10 },
              "alt": "alt", "aspectRatio": { "width": 1, "height": 1 } }
          ] }
        """)
        guard case .gallery(let gallery) = embed, case .image(let image) = gallery.items.first else {
            Issue.record("gallery としてデコードされていない: \(embed)")
            return
        }
        #expect(image.image.ref.link == "bafkreiimg")
    }

    @Test func decodeRecordWithGalleryMedia() throws {
        let media = try decode(ViewMedia.self, """
        { "$type": "app.bsky.embed.gallery#view", "items": [] }
        """)
        guard case .gallery = media else {
            Issue.record("gallery としてデコードされていない: \(media)")
            return
        }
        let unknown = try decode(ViewMedia.self, #"{ "$type": "app.bsky.embed.future#view" }"#)
        guard case .unsupported(let value) = unknown, value.type == "app.bsky.embed.future#view" else {
            Issue.record("未知のメディアが unsupported になっていない: \(unknown)")
            return
        }
    }

    /// viewer が省略された作成者・muted のない viewer も読み込めること
    @Test func decodeProfileWithoutViewer() throws {
        let embed = try decode(app.bsky.embed.Embed.self, """
        { "$type": "app.bsky.embed.record#view",
          "record": { "$type": "app.bsky.feed.defs#generatorView", "uri": "at://x", "cid": "c",
                      "did": "did:web:feed", "displayName": "Feed", "indexedAt": "2026-12-20T00:00:00Z",
                      "creator": { "did": "did:plc:abc", "handle": "alice.bsky.social", "description": "自己紹介" } } }
        """)
        guard case .viewRecord(let view) = embed, case .generatorView(let feed) = view.record else {
            Issue.record("generatorView としてデコードされていない: \(embed)")
            return
        }
        #expect(feed.creator.description == "自己紹介")
        #expect(feed.creator.viewerIfPresent == nil)
        #expect(!feed.creator.viewer.muted)
        #expect(!feed.creator.viewer.blockedBy)

        let blocked = try decode(app.bsky.feed.defs.BlockedAuthor.self, """
        { "did": "did:plc:x", "viewer": { "blockedBy": true, "blocking": "at://did:plc:me/app.bsky.graph.block/1" } }
        """)
        #expect(blocked.viewer?.blockedBy == true)
        #expect(blocked.viewer?.mutedIfPresent == nil)
    }

    @Test(arguments: [
        ("app.bsky.embed.record#viewNotFound", #""notFound": true"#),
        ("app.bsky.embed.record#viewBlocked", #""blocked": true, "author": { "did": "did:plc:x", "viewer": { "blockedBy": true } }"#),
        ("app.bsky.embed.record#viewDetached", #""detached": true"#),
        ("app.bsky.feed.defs#generatorView", #""cid": "c", "did": "did:web:feed", "creator": AUTHOR, "displayName": "Feed", "indexedAt": "2026-12-20T00:00:00Z""#),
        ("app.bsky.graph.defs#listView", #""cid": "c", "creator": AUTHOR, "name": "List", "purpose": "app.bsky.graph.defs#curatelist", "indexedAt": "2026-12-20T00:00:00Z""#),
        ("app.bsky.labeler.defs#labelerView", #""cid": "c", "creator": AUTHOR, "indexedAt": "2026-12-20T00:00:00Z""#),
        ("app.bsky.graph.defs#starterPackViewBasic", #""cid": "c", "record": { "$type": "app.bsky.graph.starterpack", "name": "Pack", "list": "at://x", "createdAt": "2026-12-20T00:00:00Z" }, "creator": AUTHOR, "indexedAt": "2026-12-20T00:00:00Z""#),
        ("app.bsky.embed.record#viewFuture", #""future": true"#),
    ])
    func decodeQuotedRecordVariants(type: String, fields: String) throws {
        let json = """
        { "$type": "app.bsky.embed.record#view",
          "record": { "$type": "\(type)", "uri": "at://did:plc:abc/x/1", \(fields.replacingOccurrences(of: "AUTHOR", with: author)) } }
        """
        let embed = try decode(app.bsky.embed.Embed.self, json)
        guard case .viewRecord(let view) = embed else {
            Issue.record("viewRecord としてデコードされていない: \(embed)")
            return
        }
        switch (type, view.record) {
        case ("app.bsky.embed.record#viewNotFound", .viewNotFound),
             ("app.bsky.embed.record#viewBlocked", .viewBlocked),
             ("app.bsky.embed.record#viewDetached", .viewDetached),
             ("app.bsky.feed.defs#generatorView", .generatorView),
             ("app.bsky.graph.defs#listView", .listView),
             ("app.bsky.labeler.defs#labelerView", .labelerView),
             ("app.bsky.graph.defs#starterPackViewBasic", .starterPackViewBasic),
             ("app.bsky.embed.record#viewFuture", .unsupported):
            break
        default:
            Issue.record("\(type) が想定外のケースになった: \(view.record)")
        }
    }
}
