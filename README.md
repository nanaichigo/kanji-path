# kanji-path

KanjiVG の SVG stroke path を JSON として管理するリポジトリ。

## データ形式

`data/kanji-paths.json` に全漢字のパスデータをまとめています。

```json
{
  "4e00": {
    "char": "一",
    "strokes": 1,
    "paths": ["M11,54.25c3.19,0.62,..."]
  },
  "4e01": {
    "char": "丁",
    "strokes": 2,
    "paths": ["M34.25,19.5c...", "M51,31.75c..."]
  }
}
```

- キー: Unicode コードポイント（16進数、先頭ゼロ省略）
- `char`: 漢字文字
- `strokes`: 画数
- `paths`: 書き順通りの SVG path `d` 属性の配列

## セットアップ

### パスデータの再生成

KanjiVG の最新リリースからパスを抽出します。

```powershell
.\scripts\extract-paths.ps1 -Variant main -Out data\kanji-paths.json
```

| オプション | 説明 |
|---|---|
| `-Variant main` | 標準セット（約6700字） |
| `-Variant all` | 異体字含む全セット |
| `-Force` | キャッシュを無視して再ダウンロード |

## ライセンス

| ファイル | ライセンス | 備考 |
|---|---|---|
| `data/kanji-paths.json` | [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) | KanjiVG 派生 |
| `data/custom/` 以下 | 独自 | KanjiVG 非依存の手書きパス |
| `scripts/` 以下 | 独自 | 抽出スクリプト |

`data/kanji-paths.json` を利用・再配布する場合は KanjiVG の帰属表示が必要です（詳細は `NOTICE` 参照）。

## データソース

[KanjiVG](https://github.com/KanjiVG/kanjivg) — Copyright (C) 2009-2025 Ulrich Apel, CC BY-SA 3.0
