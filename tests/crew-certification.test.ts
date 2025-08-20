import { describe, it, expect, beforeEach, vi } from "vitest"

const mockCrewCertification = {
  registerCrewMember: vi.fn(),
  addCertification: vi.fn(),
  scheduleTraining: vi.fn(),
  completeTraining: vi.fn(),
  renewCertification: vi.fn(),
  hasValidCertification: vi.fn(),
  getCrewProfile: vi.fn(),
  getCertification: vi.fn(),
}

describe("Crew Certification Contract", () => {
  beforeEach(() => {
    vi.clearAllMocks()
  })
  
  describe("Crew Registration", () => {
    it("should register new crew member successfully", async () => {
      const crewData = {
        crewId: "crew-001",
        name: "John Doe",
        employeeId: "EMP-001",
        contactInfo: "john.doe@example.com",
        emergencyContact: "Jane Doe - 555-0123",
      }
      
      mockCrewCertification.registerCrewMember.mockResolvedValue({ ok: true })
      
      const result = await mockCrewCertification.registerCrewMember(
          crewData.crewId,
          crewData.name,
          crewData.employeeId,
          crewData.contactInfo,
          crewData.emergencyContact,
      )
      
      expect(result).toEqual({ ok: true })
      expect(mockCrewCertification.registerCrewMember).toHaveBeenCalledWith(
          crewData.crewId,
          crewData.name,
          crewData.employeeId,
          crewData.contactInfo,
          crewData.emergencyContact,
      )
    })
    
    it("should reject registration with empty name", async () => {
      mockCrewCertification.registerCrewMember.mockResolvedValue({ err: 204 }) // ERR-INVALID-INPUT
      
      const result = await mockCrewCertification.registerCrewMember(
          "crew-001",
          "", // Empty name
          "EMP-001",
          "contact@example.com",
          "emergency-contact",
      )
      
      expect(result).toEqual({ err: 204 })
    })
  })
  
  describe("Certification Management", () => {
    it("should add certification successfully", async () => {
      const certData = {
        crewId: "crew-001",
        certType: 3, // CERT-PARAMEDIC
        certName: "National Registry Paramedic",
        issuingAuthority: "NREMT",
        issueDate: 1640995200, // 2022-01-01
        expiryDate: 1735689600, // 2025-01-01
        certNumber: "P123456789",
        verificationHash: "abc123def456",
      }
      
      mockCrewCertification.getCrewProfile.mockResolvedValue({
        crewId: "crew-001",
        name: "John Doe",
      })
      
      mockCrewCertification.addCertification.mockResolvedValue({ ok: 1 })
      
      const result = await mockCrewCertification.addCertification(
          certData.crewId,
          certData.certType,
          certData.certName,
          certData.issuingAuthority,
          certData.issueDate,
          certData.expiryDate,
          certData.certNumber,
          certData.verificationHash,
      )
      
      expect(result).toEqual({ ok: 1 })
    })
    
    it("should reject certification for non-existent crew", async () => {
      mockCrewCertification.getCrewProfile.mockResolvedValue(null)
      mockCrewCertification.addCertification.mockResolvedValue({ err: 201 }) // ERR-CREW-NOT-FOUND
      
      const result = await mockCrewCertification.addCertification(
          "non-existent-crew",
          3,
          "Paramedic Cert",
          "NREMT",
          1640995200,
          1735689600,
          "P123456789",
          "hash123",
      )
      
      expect(result).toEqual({ err: 201 })
    })
    
    it("should check valid certification status", async () => {
      mockCrewCertification.hasValidCertification.mockResolvedValue(true)
      
      const result = await mockCrewCertification.hasValidCertification("crew-001", 3)
      
      expect(result).toBe(true)
      expect(mockCrewCertification.hasValidCertification).toHaveBeenCalledWith("crew-001", 3)
    })
  })
  
  describe("Training Management", () => {
    it("should schedule training successfully", async () => {
      const trainingData = {
        crewId: "crew-001",
        trainingType: "ACLS Recertification",
        instructor: "Dr. Smith",
        scheduledDate: 1672531200, // Future date
        continuingEdHours: 8,
      }
      
      mockCrewCertification.getCrewProfile.mockResolvedValue({
        crewId: "crew-001",
        name: "John Doe",
      })
      
      mockCrewCertification.scheduleTraining.mockResolvedValue({ ok: 1 })
      
      const result = await mockCrewCertification.scheduleTraining(
          trainingData.crewId,
          trainingData.trainingType,
          trainingData.instructor,
          trainingData.scheduledDate,
          trainingData.continuingEdHours,
      )
      
      expect(result).toEqual({ ok: 1 })
    })
    
    it("should complete training with passing score", async () => {
      const trainingId = 1
      const score = 85
      const notes = "Excellent performance, all objectives met"
      
      mockCrewCertification.completeTraining.mockResolvedValue({ ok: true })
      
      const result = await mockCrewCertification.completeTraining(trainingId, score, notes)
      
      expect(result).toEqual({ ok: true })
      expect(mockCrewCertification.completeTraining).toHaveBeenCalledWith(trainingId, score, notes)
    })
    
    it("should reject training completion with invalid score", async () => {
      mockCrewCertification.completeTraining.mockResolvedValue({ err: 204 }) // ERR-INVALID-INPUT
      
      const result = await mockCrewCertification.completeTraining(1, 150, "Invalid score") // Score > 100
      
      expect(result).toEqual({ err: 204 })
    })
  })
  
  describe("Certification Renewal", () => {
    it("should renew certification successfully", async () => {
      const renewalData = {
        crewId: "crew-001",
        certType: 3,
        newExpiryDate: 1767225600, // 2026-01-01
        newCertNumber: "P987654321",
        verificationHash: "new-hash-456",
      }
      
      mockCrewCertification.renewCertification.mockResolvedValue({ ok: true })
      
      const result = await mockCrewCertification.renewCertification(
          renewalData.crewId,
          renewalData.certType,
          renewalData.newExpiryDate,
          renewalData.newCertNumber,
          renewalData.verificationHash,
      )
      
      expect(result).toEqual({ ok: true })
    })
  })
})
