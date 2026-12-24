import Leanassay
import Ritsuryo.Tax.Proofs.Inheritance

/-!
# 相続税の総額の実装の変異監査
-/

open Ritsuryo.Tax.Inheritance

set_option assay.failOnHole true
set_option assay.samples 100
set_option assay.maxSamples 1000

#assay Ritsuryo.Tax.Inheritance.compute using inh2_compute
-- 人数の上限（1,000 人）を超える入力も作る大きさにする
set_option assay.maxSize 1500

#assay Ritsuryo.Tax.Inheritance.computeChecked using inh3_heir_limit
