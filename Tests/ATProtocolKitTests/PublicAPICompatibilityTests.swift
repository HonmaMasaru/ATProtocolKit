import Foundation
import Testing
import ATProtocolKit

// 利用側の参照型に Sendable が要求されないことをコンパイル時に確認する。
private final class ClientAPI: ATProtocolAPI {
    final class Input: ATProtocolRequest {
        var text = ""
    }

    final class Output: ATProtocolResponse {
        var text: String?
    }

    typealias APIResponse = Output
    let id = "example.client"
    let type = StructureType.query
    let encoding: String? = nil
    var request = Input()
}

struct PublicAPICompatibilityTests {
    @Test func viewerFlags() throws {
        let data = Data(#"{"did":"did:plc:x","handle":"example.org","viewer":{"muted":true}}"#.utf8)
        let profile = try JSONDecoder().decode(app.bsky.actor.defs.ProfileView.self, from: data)
        let muted: Bool = profile.viewer.muted
        let blocked: Bool = profile.viewer.blockedBy
        #expect(muted)
        #expect(!blocked)
        #expect(profile.viewerIfPresent?.blockedByIfPresent == nil)
        let encoded = try JSONEncoder().encode(profile)
        let restored = try JSONDecoder().decode(app.bsky.actor.defs.ProfileView.self, from: encoded)
        #expect(restored.viewerIfPresent?.mutedIfPresent == true)
        #expect(restored.viewerIfPresent?.blockedByIfPresent == nil)
    }
}
