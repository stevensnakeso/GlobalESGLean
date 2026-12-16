import GlobalESGLean.Basic

/-!
Source: `official_sources/north-america/US/Federal/US_SEC_Cybersecurity_2023.pdf`.
SHA-256 `fd7cdab73704`; Cybersecurity Risk Management, Strategy, Governance, and Incident Disclosure, July 2023, U.S. Securities and Exchange Commission; US federal; governance dimension (with operational-risk disclosure).
This bounded model captures selected Regulation S-K Item 106 and Form 8-K Item 1.05 requirements. Evidence fields are attestations, not independently authenticated facts.
-/
namespace GlobalESGLean.Sources.US.SECCybersecurity

/-- Selected annual cybersecurity disclosure elements. -/
structure AnnualDisclosure where
  riskProcessesDescribed : Bool
  materialRiskEffectsDiscussed : Bool
  boardOversightDescribed : Bool
  managementRoleDescribed : Bool
  deriving DecidableEq, Repr

/-- Incident disclosure inputs; deadline is measured in business days after materiality determination. -/
structure IncidentDisclosure where
  material : Bool
  natureScopeTimingDescribed : Bool
  impactDescribed : Bool
  businessDaysAfterDetermination : Nat
  nationalSecurityOrPublicSafetyDelay : Bool
  deriving DecidableEq, Repr

/-- Annual risk-management and governance elements selected from Item 106. -/
def annualChecks (d : AnnualDisclosure) : Bool :=
  d.riskProcessesDescribed && d.materialRiskEffectsDiscussed && d.boardOversightDescribed && d.managementRoleDescribed

/-- Item 1.05's four-business-day timeline, with the Attorney General delay represented separately. -/
def incidentDeadlineMet (d : IncidentDisclosure) : Prop := d.businessDaysAfterDetermination ≤ 4

/-- Material incidents require the principal material aspects in this simplified attestation check. -/
def incidentChecks (d : IncidentDisclosure) : Bool :=
  !d.material || (d.natureScopeTimingDescribed && d.impactDescribed &&
    (d.businessDaysAfterDetermination ≤ 4 || d.nationalSecurityOrPublicSafetyDelay))

/-- Illustrative annual disclosure; not an issuer filing. -/
def illustrativeAnnual : AnnualDisclosure := ⟨true, true, true, true⟩

/-- Illustrative material incident filed within four business days. -/
def illustrativeIncident : IncidentDisclosure := ⟨true, true, true, 4, false⟩

/-- Both illustrative checks pass. -/
theorem illustrative_annual_checks : annualChecks illustrativeAnnual = true := by decide
/-- The illustrative incident satisfies the selected disclosure test. -/
theorem illustrative_incident_checks : incidentChecks illustrativeIncident = true := by decide
/-- A five-business-day delay without the specified exception fails. -/
theorem late_incident_fails : incidentChecks ⟨true, true, true, 5, false⟩ = false := by decide

/-- Materiality, incident facts and any lawful delay need independent legal and documentary review. -/
def humanAuditItems : List String :=
  ["materiality determination and time of determination", "incident scope and impact based on known information", "Attorney General delay eligibility and duration", "risk disclosure completeness and Inline XBRL presentation"]

end GlobalESGLean.Sources.US.SECCybersecurity
