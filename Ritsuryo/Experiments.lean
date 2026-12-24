module

public import Ritsuryo.Experiments.BasicDeduction2025
public import Ritsuryo.Experiments.LegalText.Rewrite

/-!
# 実験

条文の定式化を使った実験をまとめる。`import Ritsuryo` には入らず、`lake build Experiments` でビルドする。

- `Ritsuryo.Experiments.BasicDeduction2025`: 令和7年分の居住者の基礎控除と、税引後所得の逆転の証明。
  `lake exe tax-cliffs` が境界を探索する。
- `Ritsuryo.Experiments.LegalText`: 読替え規定の文字列の一致と適用順序の証明。
-/
