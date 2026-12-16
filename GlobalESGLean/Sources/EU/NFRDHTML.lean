import GlobalESGLean.Basic

/-!
# Non-Financial Reporting Directive (NFRD), Directive 2014/95/EU

Authentic source: OJ L 330, 15.11.2014, p. 1; CELEX `32014L0095`; PDF
`official_sources/europe/EU/CELEX%3A32014L0095%3AEN%3ATXT.pdf`, SHA-256 prefix
`b3e8e839bdd0`. Authentic OJ text manually retrieved 2026-12-16; the mirrored
HTML file remains a head-only capture. Enacted text, not consolidated.

Selective formalization of Article 1 additions to Directive 2013/34/EU,
Articles 19a and 29a, and amendment/implementation provisions in Articles 2–4.
This bounded model captures the >500 employee public-interest scope, five
statement areas, and a simplified compliance gate. It does not encode national
transposition choices, exemptions, all definitions, or assurance beyond the
statutory auditor's check that a statement is present.
-/
namespace GlobalESGLean.Sources.EU.NFRDHTML

/-- CELEX identifier. -/
def celex : String := "32014L0095"
/-- Original head-only mirrored HTML path. -/
def sourcePath : String := "official_sources/europe/EU/NFRD-2014-95-EU.html"
/-- Authentic OJ PDF SHA-256 prefix. -/
def sourceSHA256Short : String := "b3e8e839bdd0"
/-- Operative text is available in the authentic OJ PDF. -/
def normativeTextAvailable : Bool := true

/-- Article 19a(1) main scope, abstracting the statutory public-interest definition. -/
structure Undertaking where
  publicInterestEntity : Bool
  large : Bool
  employees : Nat
  deriving DecidableEq, Repr

/-- An individual undertaking is in the NFRD population when it is large,
    public-interest and exceeds 500 average employees (Article 19a(1)). -/
def inScope (u : Undertaking) : Prop :=
  u.publicInterestEntity = true ∧ u.large = true ∧ u.employees > 500

/-- Article 19a(1) mandatory non-financial statement topics. -/
inductive DisclosureTopic where
  | environmentalMatters | socialAndEmployeeMatters | humanRights
  | antiCorruptionAndBribery | businessModel
  deriving DecidableEq, Repr

/-- Selected content evidence; policies, outcomes, risks and indicators are
    represented collectively for each topic. -/
structure NonFinancialStatement where
  topics : List DisclosureTopic
  policiesOutcomesRisksIndicators : Bool
  dueDiligenceWhereRelevant : Bool
  materialityExplanationWhenOmitted : Bool
  deriving DecidableEq, Repr

/-- Checks the five content areas named in Article 19a(1). -/
def hasFiveTopics (s : NonFinancialStatement) : Bool :=
  [DisclosureTopic.environmentalMatters, DisclosureTopic.socialAndEmployeeMatters,
   DisclosureTopic.humanRights, DisclosureTopic.antiCorruptionAndBribery,
   DisclosureTopic.businessModel].all s.topics.contains

/-- Article 19a(1) selected statement content predicate. -/
def selectedContentSatisfied (s : NonFinancialStatement) : Prop :=
  hasFiveTopics s = true ∧ s.policiesOutcomesRisksIndicators = true

/-- Article 19a(1) statement obligation for the bounded in-scope population. -/
def statementRequired (u : Undertaking) (s : NonFinancialStatement) : Prop :=
  inScope u → selectedContentSatisfied s

/-- Article 19a(5): statutory auditor/audit firm checks that the statement
    (or separate report) has been provided; this is not assurance of its contents. -/
def auditorChecksPresence (statementProvided : Bool) : Prop := statementProvided = true

def sampleUndertaking : Undertaking := ⟨true, true, 501⟩
def sampleStatement : NonFinancialStatement :=
  ⟨[.environmentalMatters, .socialAndEmployeeMatters, .humanRights,
    .antiCorruptionAndBribery, .businessModel], true, true, true⟩

example : inScope sampleUndertaking := by unfold inScope; decide
example : selectedContentSatisfied sampleStatement := by unfold selectedContentSatisfied; decide
example : statementRequired sampleUndertaking sampleStatement := by
  intro _
  exact ⟨by decide, rfl⟩
example : auditorChecksPresence true := rfl
example : ¬ inScope ⟨true, true, 500⟩ := by unfold inScope; decide

end GlobalESGLean.Sources.EU.NFRDHTML
