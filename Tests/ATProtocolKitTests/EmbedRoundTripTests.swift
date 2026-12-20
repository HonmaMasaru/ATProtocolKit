import Foundation
import Testing
@testable import ATProtocolKit

struct EmbedRoundTripTests {
    private func check<T: Codable>(_ type: T.Type, _ json: String) throws {
        let input = Data(json.utf8)
        let value = try JSONDecoder().decode(type, from: input)
        let output = try JSONEncoder().encode(value)
        _ = try JSONDecoder().decode(type, from: output)
        let original = try JSONSerialization.jsonObject(with: input) as? NSObject
        let restored = try JSONSerialization.jsonObject(with: output) as? NSObject
        #expect(original == restored)
    }

    @Test func nestedVideo() throws {
        try check(app.bsky.embed.Embed.self, """
        {"$type":"app.bsky.embed.recordWithMedia#view",
         "record":{"record":{"$type":"app.bsky.embed.record#viewRecord",
            "uri":"at://x","cid":"abc","value":{"$type":"app.bsky.feed.post","text":"引用"}}},
         "media":{"$type":"app.bsky.embed.video#view","cid":"abc","playlist":"https://example.org/video"}}
        """)
        try check(app.bsky.embed.Embed.self, """
        {"$type":"app.bsky.embed.recordWithMedia",
         "record":{"record":{"uri":"at://x","cid":"abc"}},
         "media":{"$type":"app.bsky.embed.video",
            "video":{"$type":"blob","ref":{"$link":"abc"},"mimeType":"video/mp4","size":123}}}
        """)
    }

    @Test func unknownPayloads() throws {
        let unknown = """
        {"$type":"app.bsky.embed.future","items":[null,false,42,0.25,{"text":"未対応"}]}
        """
        try check(Media.self, unknown)
        try check(ViewMedia.self, unknown)
        try check(RecordViewEmbed.self, unknown)
        try check(app.bsky.embed.Gallery.Item.self, unknown)
        try check(app.bsky.embed.Gallery.ViewItem.self, unknown)
        try check([app.bsky.feed.Post].self, """
        [{"text":"a","createdAt":"2026-12-20T00:00:00Z","embed":\(unknown)},
         {"text":"b","createdAt":"2026-12-20T00:00:00Z",
          "embed":{"$type":"app.bsky.embed.video#view","cid":"abc","playlist":"https://example.org/video"}}]
        """)
    }

    @Test func uploadBody() throws {
        let bytes = Data([0, 1, 128, 255])
        let upload = com.atproto.repo.uploadBlob(data: bytes, mimeType: "video/mp4")
        let request = try upload.makeURLRequest(host: "example.org")
        #expect(request.httpMethod == "POST")
        #expect(request.httpBody == bytes)
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "video/mp4")
    }
}
