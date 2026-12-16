import GlobalESGLean.Basic

/-!
# EU Taxonomy Article 8 disclosure: bounded model

Commission Delegated Regulation (EU) 2021/2178 of 6 July 2021, OJ L 443,
10.12.2021, p. 9; CELEX 32021R2178. Authentic OJ text manually retrieved
2026-12-16 from `official_sources/europe/EU/CELEX%3A32021R2178%3AEN%3ATXT.pdf`,
SHA-256 prefix `39b70a777522`; the mirrored HTML file remains a head-only capture.

Models selected Article 2 (non-financial undertaking disclosures), Annex I
(turnover, CapEx and OpEx KPIs, explanations and DNSH disclosure) and the
article-level rule that those disclosures are made under Article 8 of Regulation
(EU) 2020/852. Annex I's DNSH reporting includes specified objective-level
information. This is not an implementation of technical screening criteria or
an SFDR principal-adverse-impact statement: PAI statements belong to SFDR, not
this instrument. Values are supplied assessments; no legal-compliance conclusion
or exhaustive annex/formula model is claimed.
-/
namespace GlobalESGLean.Sources.EU.TaxonomyDisclosureHTML
/-- CELEX metadata. -/
def celex : String := "32021R2178"
/-- Assigned source path. -/
def sourcePath : String := "official_sources/europe/EU/Taxonomy-Disclosure-2021-2178.html"
/-- Short checksum of the mirrored HTML. -/
def sourceSHA256Short : String := "15d2c424001d"
/-- Operative text is modeled from the separately retrieved OJ PDF. -/
def normativeTextAvailable : Bool := true

/-- Six taxonomy environmental objectives, as the disclosure framework's DNSH dimensions. -/
inductive Objective where
  | climateMitigation | climateAdaptation | water | circularEconomy | pollution | biodiversity
  deriving DecidableEq, Repr

/-- Undertaking KPI inputs; Annex I computation and consolidation details are abstracted. -/
structure UndertakingKPIs where
  turnoverPercent : Nat
  capexPercent : Nat
  opexPercent : Nat
  explainsMethodology : Bool
  deriving DecidableEq, Repr

/-- Annex I requires disclosure of the relevant KPI proportions and accompanying information. -/
def validPercent (n : Nat) : Prop := n ≤ 100
def kpisDisclosable (k : UndertakingKPIs) : Prop :=
  validPercent k.turnoverPercent ∧ validPercent k.capexPercent ∧
  validPercent k.opexPercent ∧ k.explainsMethodology = true

/-- Reported DNSH outcomes by objective; assessed externally against applicable criteria. -/
structure DNSHDisclosure where
  mitigation : Bool
  adaptation : Bool
  water : Bool
  circularEconomy : Bool
  pollution : Bool
  biodiversity : Bool
  providesObjectiveInformation : Bool
  deriving DecidableEq, Repr

def dnsHDisclosureComplete (d : DNSHDisclosure) : Prop :=
  d.providesObjectiveInformation = true ∧ d.mitigation = true ∧
  d.adaptation = true ∧ d.water = true ∧ d.circularEconomy = true ∧
  d.pollution = true ∧ d.biodiversity = true

/-- An illustrative positive KPI set, not an issuer or compliance determination. -/
def sampleKPIs : UndertakingKPIs := ⟨40, 30, 20, true⟩
def sampleDNSH : DNSHDisclosure := ⟨true, true, true, true, true, true, true⟩
example : kpisDisclosable sampleKPIs := by unfold kpisDisclosable validPercent sampleKPIs; decide
example : dnsHDisclosureComplete sampleDNSH := by unfold dnsHDisclosureComplete sampleDNSH; decide
example : ¬ validPercent 101 := by unfold validPercent; decide
end GlobalESGLean.Sources.EU.TaxonomyDisclosureHTML
