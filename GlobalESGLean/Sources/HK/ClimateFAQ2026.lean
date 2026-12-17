import GlobalESGLean.Basic

/-!
SHA-256 `2002ddd84106`; HKEX consolidated issuer FAQs, November 2026, Hong Kong; ESG, climate and governance.
Source: `official_sources/asia-pacific/HK/HKEX_ESG_Climate_FAQ_Consolidated_2026_en.pdf`.
FAQ guidance is interpretive; the Listing Rules control in case of conflict. Chinese mirror `official_sources/asia-pacific/HK/HKEX_ESG_Climate_FAQ_Consolidated_2026_zh.pdf` (SHA256 ead9a4c10e02) is represented here, not formalized separately. Structural review on 2026-12-16 found the same document title (November 2026 consolidated Guidance Materials), matching TOC topics and section 17.2 FAQ numbering (No.1–21), and matching climate FAQ requirements, dates and rule references across Chinese and English; the 846 vs 782 extracted page counts reflect pagination/language differences, not additional normative content. Equivalence is confirmed at structural level for the ESG/climate FAQ content; this is not a claim of page-for-page identity across the full guide. Note: the source is HKEX's consolidated "Guidance Materials for Listed Issuers" (approx. 270k words); this module models only the climate-related FAQ content, not the entire document.
-/
namespace GlobalESGLean.Sources.HK.ClimateFAQ2026

/-- Record of the reporting period and the issuer's climate FAQ evidence. -/
structure FAQDisclosure where
  yearStart : Nat
  scope1TCO2e : Nat
  scope2TCO2e : Nat
  scope3Included : Bool
  methodologyExplained : Bool
  reliefBasisExplained : Bool
  deriving DecidableEq, Repr
/-- Scope 1 and 2 sum with bounded natural-number arithmetic. -/
def scope12 (d : FAQDisclosure) : Nat := d.scope1TCO2e + d.scope2TCO2e
/-- Whether the listed methodology and any claimed relief are explained. -/
def explanationsPresent (d : FAQDisclosure) : Bool := d.methodologyExplained && d.reliefBasisExplained
/-- Scope 3 inclusion is tracked separately; its exact applicability is not inferred by this predicate. -/
def scope3EvidenceRecorded (d : FAQDisclosure) : Bool := d.scope3Included
/-- Synthetic FAQ disclosure values. -/
def sample : FAQDisclosure := ⟨2026, 15, 25, true, true, true⟩
/-- Sample disclosure explanations are present. -/
theorem sample_explanations : explanationsPresent sample = true := by decide
/-- FAQs do not replace operative rule text or issuer-specific legal analysis. -/
def interpretationNote : String := "FAQ answers are guidance; check operative Listing Rules and applicable phase/relief."

end GlobalESGLean.Sources.HK.ClimateFAQ2026
