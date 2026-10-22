// src/framework/config/config.service.ts
import { Injectable } from '@angular/core';
import { CLIENT_CONFIGS } from 'src/assets/config/client-config';

@Injectable({
  providedIn: 'root'
})
export class ConfigService {
  private config: any;

  constructor() {
    const clientCode = (process.env['NG_APP_CLIENT'] || '').toUpperCase();

    if (!clientCode) {
      throw new Error(
        '❌ Missing client code. Run with: NG_APP_CLIENT=FML ionic serve'
      );
    }

    const rawConfig = CLIENT_CONFIGS[clientCode];
    if (!rawConfig) {
      throw new Error(`❌ No config found for client code: ${clientCode}`);
    }

    const isProd = process.env['IONIC_ENV'] === 'prod';

    this.config = {
      ...rawConfig,
      apiUrl: isProd ? rawConfig.PROD_apiUrl : rawConfig.apiUrl
    };
  }

  get(key: string) {
    return this.config[key];
  }

  getAll() {
    return this.config;
  }
}
