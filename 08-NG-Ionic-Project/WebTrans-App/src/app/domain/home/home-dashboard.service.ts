import { Injectable } from '@angular/core';
import { Observable, map, shareReplay, throwError } from 'rxjs';
import { RestApiService } from 'src/services/api.service';

export type HomeRange = 'TODAY' | '7_DAYS' | 'MONTH';

export interface HomeDashboardContext {
  branchCode: number;
  departmentCode: number | null;
  financialYearCode: number | null;
  loginUser: number | null;
}

export interface HomeKpis {
  ActiveCn: number;
  ActiveCnChangePercent: number | null;
  PendingPod: number;
  Dispatches: number;
}

export interface BookingTrendPoint { Date: string; Count: number; }
export interface DeliveryStatus {
  Delivered: number; InTransit: number; PendingPod: number;
  PendingConnection?: number; PendingDelivery?: number; OutForDelivery?: number; Other?: number;
}
export interface PendingActionRow { Id: string; Party: string; ActionType: string; AgeDays: number; TargetRoute: string; }
export interface RecentActivityRow { Id: string; Module: string; Party: string; CreatedAt: string; TargetRoute: string; }
export interface ModuleCountRow { Module: string; TodayCount: number | null; CountLabel?: string; }

export interface HomeDashboardData {
  kpis: HomeKpis;
  bookingTrend: BookingTrendPoint[];
  deliveryStatus: DeliveryStatus;
  pendingActions: PendingActionRow[];
  recentActivity: RecentActivityRow[];
  moduleCounts: ModuleCountRow[];
}

@Injectable({ providedIn: 'root' })
export class HomeDashboardService {
  private readonly cache = new Map<string, Observable<HomeDashboardData>>();

  constructor(private api: RestApiService) {}

  load(context: HomeDashboardContext, range: HomeRange, refresh = false): Observable<HomeDashboardData> {
    const key = `${context.branchCode}|${context.departmentCode}|${context.financialYearCode}|${context.loginUser}|${range}`;
    if (refresh) this.cache.delete(key);
    const cached = this.cache.get(key);
    if (cached) return cached;

    const request = {
      ProcedureName: 'lgt_sp_home_dashboard',
      Parms: JSON.stringify({
        BranchCode: context.branchCode,
        DepartmentCode: context.departmentCode,
        FinancialYearCode: context.financialYearCode,
        LoginUser: context.loginUser,
        Range: range,
      }),
      SendSessionData: 'False',
    };

    const result = this.api.getPostApiResponse1('LGT_TOOLS', 'executesp', request, this).pipe(
      map(response => this.mapResponse(response)),
      /* refCount keeps switchMap cancellation real while the request is in
         flight; completed values remain replayable for the session cache. */
      shareReplay({ bufferSize: 1, refCount: true }),
    );
    this.cache.set(key, result);
    return result;
  }

  private mapResponse(response: any): HomeDashboardData {
    if (Number(response?.Result) === -1) {
      throw new Error(response?.ErrorMsg || 'Dashboard request failed.');
    }
    const primaryPackets = response?.DataOutPackets;
    const packets = primaryPackets && Object.keys(primaryPackets).length
      ? primaryPackets
      : response?.oDataOutPackets;
    if (!packets) throw new Error('Dashboard response did not contain result packets.');

    const rows = <T>(name: string): T[] => {
      const value = packets[name];
      if (Array.isArray(value)) return value as T[];
      try { return JSON.parse(value || '[]') as T[]; }
      catch { throw new Error(`Dashboard packet ${name} is invalid.`); }
    };

    const kpis = rows<HomeKpis>('Result1')[0];
    const deliveryStatus = rows<DeliveryStatus>('Result3')[0];
    if (!kpis || !deliveryStatus) throw new Error('Dashboard summary packets are missing.');

    return {
      kpis,
      bookingTrend: rows<BookingTrendPoint>('Result2'),
      deliveryStatus,
      pendingActions: rows<PendingActionRow>('Result4'),
      recentActivity: rows<RecentActivityRow>('Result5'),
      moduleCounts: rows<ModuleCountRow>('Result6'),
    };
  }
}
