// IDShard SDK Package
// Developer SDK for Web3 identity verification integration

import { StacksNetwork, StacksTestnet, StacksMainnet } from '@stacks/network';
import { callReadOnlyFunction, cvToValue } from '@stacks/transactions';
import { IdentityToken, APIResponse } from '@idshard/types';

export interface IDShardConfig {
  network: 'testnet' | 'mainnet';
  contractAddress: string;
  apiUrl: string;
}

export class IDShardSDK {
  private network: StacksNetwork;
  private contractAddress: string;
  private apiUrl: string;

  constructor(config: IDShardConfig) {
    this.network = config.network === 'mainnet' ? new StacksMainnet() : new StacksTestnet();
    this.contractAddress = config.contractAddress;
    this.apiUrl = config.apiUrl;
  }

  /**
   * Check if a user has a valid identity token
   */
  async hasValidToken(userAddress: string): Promise<boolean> {
    try {
      const result = await callReadOnlyFunction({
        contractAddress: this.contractAddress,
        contractName: 'identity-token',
        functionName: 'has-valid-token',
        functionArgs: [],
        network: this.network,
        senderAddress: userAddress,
      });

      return cvToValue(result) as boolean;
    } catch (error) {
      console.error('Error checking token validity:', error);
      return false;
    }
  }

  /**
   * Get user's identity token details
   */
  async getUserToken(userAddress: string): Promise<IdentityToken | null> {
    try {
      const result = await callReadOnlyFunction({
        contractAddress: this.contractAddress,
        contractName: 'identity-token',
        functionName: 'get-user-token',
        functionArgs: [],
        network: this.network,
        senderAddress: userAddress,
      });

      const tokenData = cvToValue(result);
      return tokenData ? (tokenData as IdentityToken) : null;
    } catch (error) {
      console.error('Error getting user token:', error);
      return null;
    }
  }

  /**
   * Get user's verification level
   */
  async getVerificationLevel(userAddress: string): Promise<number | null> {
    try {
      const result = await callReadOnlyFunction({
        contractAddress: this.contractAddress,
        contractName: 'identity-token',
        functionName: 'get-verification-level',
        functionArgs: [],
        network: this.network,
        senderAddress: userAddress,
      });

      const level = cvToValue(result);
      return level !== null ? (level as number) : null;
    } catch (error) {
      console.error('Error getting verification level:', error);
      return null;
    }
  }

  /**
   * Start verification process via API
   */
  async startVerification(userAddress: string, documentType: string): Promise<APIResponse> {
    try {
      const response = await fetch(`${this.apiUrl}/verification/start`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          userAddress,
          documentType,
        }),
      });

      return await response.json();
    } catch (error) {
      return {
        success: false,
        error: 'Failed to start verification process',
      };
    }
  }

  /**
   * Check verification status
   */
  async getVerificationStatus(verificationId: string): Promise<APIResponse> {
    try {
      const response = await fetch(`${this.apiUrl}/verification/${verificationId}`);
      return await response.json();
    } catch (error) {
      return {
        success: false,
        error: 'Failed to get verification status',
      };
    }
  }
}

// Export default configuration
export const defaultConfig: IDShardConfig = {
  network: 'testnet',
  contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.identity-token',
  apiUrl: 'http://localhost:3000/api',
};

// Export convenience function
export function createIDShardSDK(config?: Partial<IDShardConfig>): IDShardSDK {
  return new IDShardSDK({ ...defaultConfig, ...config });
}