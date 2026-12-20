import Foundation
import Testing
@testable import ATProtocolKit

struct VideoEmbedTests {
    @Test func decodeVideoView() throws {
        let json = """
        {
            "$type": "app.bsky.embed.video#view",
            "cid": "bafkreiabc",
            "playlist": "https://video.bsky.app/watch/did/cid/playlist.m3u8",
            "thumbnail": "https://video.bsky.app/watch/did/cid/thumbnail.jpg",
            "alt": "動画",
            "aspectRatio": { "width": 1920, "height": 1080 }
        }
        """
        let embed = try JSONDecoder().decode(app.bsky.embed.Embed.self, from: Data(json.utf8))
        guard case .viewVideo(let view) = embed else {
            Issue.record("viewVideo としてデコードされていない: \(embed)")
            return
        }
        #expect(view.cid == "bafkreiabc")
        #expect(view.playlist.hasSuffix("playlist.m3u8"))
        #expect(view.aspectRatio?.width == 1920)
    }

    @Test func decodeVideoRecord() throws {
        let json = """
        {
            "$type": "app.bsky.embed.video",
            "video": {
                "$type": "blob",
                "ref": { "$link": "bafkreivideo" },
                "mimeType": "video/mp4",
                "size": 12345
            },
            "aspectRatio": { "width": 9, "height": 16 }
        }
        """
        let embed = try JSONDecoder().decode(app.bsky.embed.Embed.self, from: Data(json.utf8))
        guard case .video(let video) = embed else {
            Issue.record("video としてデコードされていない: \(embed)")
            return
        }
        #expect(video.video.ref.link == "bafkreivideo")
        #expect(video.video.mimeType == "video/mp4")
    }

    @Test func decodeRecordWithVideoMediaView() throws {
        let json = """
        {
            "$type": "app.bsky.embed.video#view",
            "cid": "bafkreiabc",
            "playlist": "https://video.bsky.app/playlist.m3u8"
        }
        """
        let media = try JSONDecoder().decode(ViewMedia.self, from: Data(json.utf8))
        guard case .video = media else {
            Issue.record("video としてデコードされていない: \(media)")
            return
        }
    }

    @Test func encodeCreateRecordVideoEmbed() throws {
        let blob = app.bsky.embed.Video.Blob(ref: .init(link: "bafkreivideo"), mimeType: "video/mp4", size: 100)
        let embed = com.atproto.repo.Embed(video: .init(video: blob, alt: "alt", aspectRatio: .init(width: 16, height: 9)))
        let data = try JSONEncoder().encode(embed)
        let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["$type"] as? String == "app.bsky.embed.video")
        let video = try #require(object["video"] as? [String: Any])
        #expect(video["$type"] as? String == "blob")
        #expect(video["mimeType"] as? String == "video/mp4")
        #expect((video["ref"] as? [String: Any])?["$link"] as? String == "bafkreivideo")
        #expect(object["images"] == nil)
    }

    /// 動画付き投稿・動画付き引用投稿・動画投稿の引用を含むタイムラインを読み込めること
    @Test func decodeTimelineWithVideoPosts() throws {
        let author = """
        { "did": "did:plc:abc", "handle": "alice.bsky.social", "displayName": "Alice",
          "avatar": "https://cdn.bsky.app/avatar.jpg",
          "viewer": { "muted": false, "blockedBy": false }, "labels": [] }
        """
        let videoBlob = """
        { "$type": "blob", "ref": { "$link": "bafkreivideo" }, "mimeType": "video/mp4", "size": 1000 }
        """
        let videoView = """
        { "$type": "app.bsky.embed.video#view", "cid": "bafkreivideo",
          "playlist": "https://video.bsky.app/watch/did/cid/playlist.m3u8",
          "thumbnail": "https://video.bsky.app/watch/did/cid/thumbnail.jpg",
          "aspectRatio": { "width": 1080, "height": 1920 } }
        """
        let json = """
        {
          "cursor": "next",
          "feed": [
            {
              "post": {
                "uri": "at://did:plc:abc/app.bsky.feed.post/1", "cid": "bafy1",
                "author": \(author),
                "record": {
                  "$type": "app.bsky.feed.post", "text": "動画です",
                  "createdAt": "2026-12-20T00:00:00.000Z", "langs": ["ja"],
                  "embed": { "$type": "app.bsky.embed.video", "video": \(videoBlob),
                             "aspectRatio": { "width": 1080, "height": 1920 } }
                },
                "embed": \(videoView),
                "replyCount": 0, "repostCount": 0, "likeCount": 1, "quoteCount": 0,
                "indexedAt": "2026-12-20T00:00:01.000Z",
                "viewer": { "threadMuted": false, "embeddingDisabled": false },
                "labels": []
              }
            },
            {
              "post": {
                "uri": "at://did:plc:abc/app.bsky.feed.post/2", "cid": "bafy2",
                "author": \(author),
                "record": {
                  "$type": "app.bsky.feed.post", "text": "動画付きで引用",
                  "createdAt": "2026-12-20T00:00:00.000Z",
                  "embed": {
                    "$type": "app.bsky.embed.recordWithMedia",
                    "record": { "$type": "app.bsky.embed.record",
                                "record": { "uri": "at://did:plc:abc/app.bsky.feed.post/1", "cid": "bafy1" } },
                    "media": { "$type": "app.bsky.embed.video", "video": \(videoBlob) }
                  }
                },
                "embed": {
                  "$type": "app.bsky.embed.recordWithMedia#view",
                  "record": {
                    "record": {
                      "$type": "app.bsky.embed.record#viewRecord",
                      "uri": "at://did:plc:abc/app.bsky.feed.post/1", "cid": "bafy1",
                      "author": \(author),
                      "value": { "$type": "app.bsky.feed.post", "text": "動画です",
                                 "createdAt": "2026-12-20T00:00:00.000Z" },
                      "labels": [], "likeCount": 1,
                      "embeds": [\(videoView)],
                      "indexedAt": "2026-12-20T00:00:01.000Z"
                    }
                  },
                  "media": \(videoView)
                },
                "indexedAt": "2026-12-20T00:00:02.000Z"
              }
            }
          ]
        }
        """
        let response = try JSONDecoder().decode(app.bsky.feed.getTimeline.Response.self, from: Data(json.utf8))
        #expect(response.feed.count == 2)

        guard case .viewVideo(let view) = response.feed[0].post.embed else {
            Issue.record("1件目の動画を読み込めていない")
            return
        }
        #expect(view.thumbnail?.hasSuffix("thumbnail.jpg") == true)
        guard case .video = response.feed[0].post.record?.embed else {
            Issue.record("1件目の record.embed を読み込めていない")
            return
        }

        guard case .viewRecordWithMedia(let quote) = response.feed[1].post.embed else {
            Issue.record("2件目の引用を読み込めていない")
            return
        }
        guard case .video = quote.media else {
            Issue.record("引用のメディア動画を読み込めていない")
            return
        }
        guard case .viewRecord(let quoted) = quote.record.record,
              case .viewVideo = quoted.embeds?.first else {
            Issue.record("引用元の動画を読み込めていない")
            return
        }
    }

    @Test func decodeUploadBlobResponse() throws {
        let json = """
        { "blob": { "$type": "blob", "ref": { "$link": "bafkreivideo" }, "mimeType": "video/mp4", "size": 100 } }
        """
        let response = try JSONDecoder().decode(com.atproto.repo.uploadBlob.Response.self, from: Data(json.utf8))
        let blob = app.bsky.embed.Video.Blob(response.blob)
        #expect(blob.mimeType == "video/mp4")
        #expect(blob.ref.link == "bafkreivideo")
    }
}
