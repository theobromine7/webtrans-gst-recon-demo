import { Injectable, inject } from '@angular/core';
import { RestApiService } from 'src/services/api.service';
import { LocalStorageService } from './localstorage.service';

export interface LrLookupMatch {
  rowId: string;
  lrNo: string;
}

/**
 * Finds the CN (LR) record for a scanned or typed LR number, for screens that
 * need to open the entry directly (Home scan).
 *
 * Uses the same stored procedure and parameters as the CN List
 * (lgt_sp_lr_getSearchBrowseResult through LGT_TOOLS/executesp), but with the
 * date range open and both the Open and Closed tabs, so any CN of the login
 * branch is found. The procedure matches partially (LIKE on CN id, manual CN id
 * and vehicle), so only an exact CN id / manual CN id match is accepted here.
 */
@Injectable({ providedIn: 'root' })
export class LrLookupService {
  private readonly api = inject(RestApiService);
  private readonly storage = inject(LocalStorageService);

  async findByLrNo(lrNo: string): Promise<LrLookupMatch | null> {
    const wanted = String(lrNo || '').trim();
    if (!wanted) { return null; }
    const [open, closed] = await Promise.all([this.search(wanted, 'Open'), this.search(wanted, 'Closed')]);
    const rows = [...open, ...closed];
    const same = (value: any) => String(value ?? '').trim().toLowerCase() === wanted.toLowerCase();
    const match = rows.find(row => same(row['CN ID']))
      // The manual CN id column is named with a trailing tab in the procedure.
      || rows.find(row => Object.keys(row).some(key => key.trim() === 'Manual CN ID' && same(row[key])));
    return match ? { rowId: String(match.RowId), lrNo: String(match['CN ID'] ?? wanted).trim() } : null;
  }

  private search(lrNo: string, tab: 'Open' | 'Closed'): Promise<any[]> {
    const session: any = this.storage.getSessionData();
    const parms = {
      sLrId: lrNo,
      dCreatedDate: null,
      sConsignor: '-1',
      sConsignee: '-1',
      sLrOpsStatus: '-1',
      nLoginUser: session?.LoginUser?.Code || '%',
      TabChoice: tab,
      nUserLoginBranch: session?.LoginBranch?.Code,
      dFromDate: null,
      dToDate: null,
    };
    const packets = {
      ProcedureName: 'lgt_sp_lr_getSearchBrowseResult',
      Parms: JSON.stringify(parms),
      SendSessionData: 'False',
    };
    const request = new Promise<any[]>((resolve, reject) => {
      this.api.getPostApiResponse('LGT_TOOLS', 'executesp', packets, true, (response: any) => {
        if (!response || response.Result === -1) { reject(new Error(response?.ErrorMsg || 'Unable to reach the server.')); return; }
        resolve(response?.oDataOutPackets?.Result1 || []);
      });
    });
    // getPostApiResponse never calls back on a transport failure.
    const timeout = new Promise<any[]>((_, reject) =>
      setTimeout(() => reject(new Error('Unable to reach the server. Please retry.')), 45000));
    return Promise.race([request, timeout]);
  }
}
