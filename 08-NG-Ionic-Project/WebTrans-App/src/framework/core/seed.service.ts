import { Injectable, inject } from '@angular/core';
import { RestApiService } from 'src/services/api.service';

/** Dropdown/app-variable lists shared by the CN and Short GC entry screens. */
const SEED_COMPONENT = 'LGT_LR';
const SEED_CONTEXT = 'getEntryPageData';
const SEED_LISTS = [
  'BRANCH', 'LR_OPS_STATUS', 'LR_TYPES', 'LR_PAYMENT_TYPES', 'GC_PAYABLE_BY',
  'DELIVERY_TYPE', 'TRANSPORT_MODE', 'PACKAGING_TYPES', 'GEN_UNITS',
].join(',');

export interface SeedData {
  lists: Record<string, any>;
  variables: Record<string, any>;
  loadedAt: number;
}

/**
 * Branch masters fetched once per app session and kept in memory, mirroring how
 * the reference app seeds its home screen: the first visit shows a "syncing"
 * line, later visits read the cache and go straight to "ready".
 */
@Injectable({ providedIn: 'root' })
export class SeedService {
  private api = inject(RestApiService);
  private cache: SeedData | null = null;
  private inFlight: Promise<SeedData> | null = null;

  /** Cached masters, or null when nothing has been loaded yet. */
  get seedData(): SeedData | null {
    return this.cache;
  }

  clear(): void {
    this.cache = null;
    this.inFlight = null;
  }

  /** Resolves from cache, joins a call already running, or starts a new one. */
  load(): Promise<SeedData> {
    if (this.cache) { return Promise.resolve(this.cache); }
    if (this.inFlight) { return this.inFlight; }

    this.inFlight = new Promise<SeedData>((resolve, reject) => {
      const packets = {
        AppVariableNames: '',
        AppListRefNames: SEED_LISTS,
        EntityRowId: '-1',
      };

      // false = no blocking overlay; the home screen reports progress inline.
      this.api.getPostApiResponse(SEED_COMPONENT, SEED_CONTEXT, packets, false, (response: any) => {
        try {
          if (!response || response.Result === -1) {
            reject(response?.ErrorMsg || 'Unable to reach the server.');
            return;
          }
          const parse = (raw: any) => {
            try { return raw ? JSON.parse(raw) : {}; } catch { return {}; }
          };
          this.cache = {
            lists: parse(response.DataOutPackets?.['DropdownList']),
            variables: parse(response.DataOutPackets?.['AppVariables']),
            loadedAt: Date.now(),
          };
          resolve(this.cache);
        } catch (err: any) {
          reject(err?.message || 'Could not read the branch masters.');
        } finally {
          this.inFlight = null;
        }
      });
    });

    /* getPostApiResponse never calls back on a transport failure, so without
       this the promise would hang and the status line would spin for ever. */
    const timeout = new Promise<SeedData>((_, reject) =>
      setTimeout(() => reject('Unable to reach the server. Please retry.'), 45000));

    this.inFlight = Promise.race([this.inFlight, timeout]).catch((err) => {
      this.inFlight = null;
      throw err;
    });

    return this.inFlight;
  }
}
