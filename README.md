# ATProtocolKit

ライブラリの最低要件は Swift Tools 6.4、iOS 16 または macOS 13 です。

## 埋め込み対応版への移行

引用先の型と公開列挙型のケースが変わるため、次のメジャーリリース向けの変更です。

- `PostView.facets` は非推奨です。投稿本文の `post.record?.facets` を参照してください。
- `ProfileView.viewer` は未取得の場合に空の状態を返し、`muted` と `blockedBy` は省略時に `false` を返します。未取得と明示的な値を区別するには `viewerIfPresent`、`mutedIfPresent`、`blockedByIfPresent` を使ってください。
- `Record.View.record` は `RecordViewEmbed` になりました。従来の `view.record.uri` などは、引用先が投稿であることを確認してから参照してください。

```swift
if case .viewRecord(let post) = view.record {
    print(post.uri)
}
```

`Embed`、`Media`、`ViewMedia`、`RecordViewEmbed` を網羅する `switch` には新しいケースの処理を追加してください。
未対応の要素は `.unsupported(let value)` で受け取り、`value.type` で識別できます。
未対応の要素を再エンコードすると、その要素の未知のフィールドも保存されます。
