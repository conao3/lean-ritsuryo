import Leanassay
import Ritsuryo.Tax.Proofs.Income

/-!
# 所得税の実装の変異監査

`#assay` は指定した関数を少しずつ壊した版を作り、`using` の定理がその版を退けるかを調べる。どの定理にも
退けられず、結果の変わる版（HOLE）があればビルドが失敗する。
-/

open Ritsuryo.Tax.Income

set_option assay.failOnHole true

-- 速算表の最高の区分（4,000 万円超）まで入力が届く大きさにする
set_option assay.maxSize 60000000

#assay Ritsuryo.Tax.Income.quickCents using tax1_quick_eq_spec
#assay Ritsuryo.Tax.Income.compute using tax6_compute tax7_surtax_split
