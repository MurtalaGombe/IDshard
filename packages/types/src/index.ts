// IDShard Types Package
// Shared TypeScript types and interfaces

export interface IdentityToken {
  tokenId: string;
  owner: string;
  verificationHash: string;
  issuedAt: number;
  expiresAt?: number;
  revoked: boolean;
  verificationLevel: number;
}

export interface VerificationRequest {
  id: string;
  userId: string;
  documentType: DocumentType;
  status: VerificationStatus;
  createdAt: Date;
  updatedAt: Date;
}

export enum DocumentType {
  PASSPORT = 'passport',
  DRIVERS_LICENSE = 'drivers_license',
  NATIONAL_ID = 'national_id',
  UTILITY_BILL = 'utility_bill'
}

export enum VerificationStatus {
  PENDING = 'pending',
  IN_PROGRESS = 'in_progress',
  APPROVED = 'approved',
  REJECTED = 'rejected',
  EXPIRED = 'expired'
}

export interface User {
  id: string;
  walletAddress: string;
  email?: string;
  createdAt: Date;
  updatedAt: Date;
}

export interface ZKProof {
  proof: string;
  publicSignals: string[];
  verificationKey: string;
}

export interface APIResponse<T = any> {
  success: boolean;
  data?: T;
  error?: string;
  message?: string;
}