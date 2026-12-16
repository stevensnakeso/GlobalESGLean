import GlobalESGLean.Basic

/-!
# CSRD source-capture metadata — NOT a normative formalization

Assigned source: official_sources/europe/EU/CSRD-2022-2464.html;
SHA-256 f5c60b39543a; CELEX 32022L2464, Directive (EU) 2022/2464,
European Parliament and Council, EU jurisdiction, ESG sustainability reporting.
The captured file contains a document head, title and ELI metadata but NO body,
Articles or Annexes. The live CELEX endpoint returned HTTP 202 with an empty body;
PDF fallback retrieval also failed. No CSRD population thresholds, dates or
obligations are asserted here. This module records the verification gap only.
The ESRS consolidated reference quotes some CSRD references, but is not used to
reconstruct this separate instrument's normative content.
-/
namespace GlobalESGLean.Sources.EU.CSRD

/-- CELEX identifier found in the captured document's ELI metadata. -/
def celex : String := "32022L2464"

/-- Repository source whose checksum identifies the head-only capture, not legal text. -/
def sourcePath : String := "official_sources/europe/EU/CSRD-2022-2464.html"

/-- Short SHA-256 from the supplied source manifest. -/
def sourceSHA256Short : String := "f5c60b39543a"

/-- False explicitly prevents interpreting this metadata module as a completed conversion. -/
def normativeTextAvailable : Bool := false

/-- A normative CSRD conversion remains deferred pending an authentic full-text source. -/
def normativeConversionDeferred : Prop := normativeTextAvailable = false

/-- The metadata-only module explicitly witnesses its own incomplete normative coverage. -/
theorem conversion_deferred : normativeConversionDeferred := rfl

end GlobalESGLean.Sources.EU.CSRD
