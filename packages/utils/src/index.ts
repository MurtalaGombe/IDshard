// IDShard Utils Package
// Shared utilities and helper functions

import { createHash } from 'crypto';

/**
 * Generate a hash for verification data
 */
export function generateVerificationHash(data: string): string {
  return createHash('sha256').update(data).digest('hex');
}

/**
 * Validate wallet address format
 */
export function isValidStacksAddress(address: string): boolean {
  // Basic Stacks address validation
  return /^S[0-9A-Z]{39}$/.test(address) || /^ST[0-9A-Z]{38}$/.test(address);
}

/**
 * Generate random string for nonces
 */
export function generateNonce(length: number = 32): string {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  let result = '';
  for (let i = 0; i < length; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return result;
}

/**
 * Format timestamp to readable date
 */
export function formatTimestamp(timestamp: number): string {
  return new Date(timestamp * 1000).toISOString();
}

/**
 * Validate document type
 */
export function isValidDocumentType(type: string): boolean {
  const validTypes = ['passport', 'drivers_license', 'national_id', 'utility_bill'];
  return validTypes.includes(type);
}

/**
 * Encrypt sensitive data (placeholder)
 */
export function encryptData(data: string, key: string): string {
  // TODO: Implement proper encryption
  return Buffer.from(data).toString('base64');
}

/**
 * Decrypt sensitive data (placeholder)
 */
export function decryptData(encryptedData: string, key: string): string {
  // TODO: Implement proper decryption
  return Buffer.from(encryptedData, 'base64').toString('utf8');
}