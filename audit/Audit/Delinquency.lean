import Leanassay
import Ritsuryo.Tax.Proofs.Delinquency

/-!
# 延滞税と利子税の実装の変異監査
-/

open Ritsuryo.Tax.Delinquency

set_option assay.failOnHole true
set_option assay.samples 60
set_option assay.maxSamples 1000

#assay Ritsuryo.Tax.Delinquency.interestTax using del4_interest_tax
#assay Ritsuryo.Tax.Delinquency.delinquencyTax using del3_no_accrual_by_legal_due_date
