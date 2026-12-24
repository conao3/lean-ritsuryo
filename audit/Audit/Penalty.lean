import Leanassay
import Ritsuryo.Tax.Proofs.Penalty

/-!
# 加算税の実装の変異監査

無申告加算税の区分の計算を対象にする。種類と時期で分岐する `compute` は、`#assay` が 90 秒で
終わらないため対象に含めず、PEN-2 の証明と `Tests/Tax.lean` の計算例で確かめる。
-/

open Ritsuryo.Tax.Penalty

set_option assay.failOnHole true

#assay Ritsuryo.Tax.Penalty.noReturnCents using pen1_no_return_tiers
