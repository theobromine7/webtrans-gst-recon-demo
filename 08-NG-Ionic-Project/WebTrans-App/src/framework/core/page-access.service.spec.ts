import { TestBed } from '@angular/core/testing';
import { Router, UrlTree, provideRouter } from '@angular/router';
import { ToastController } from '@ionic/angular';
import { domainRoutes } from 'src/app/domain/domain-routing.module';
import { pageAccessGuard } from 'src/framework/guards/page-access.guard';
import { LocalStorageService } from './localstorage.service';
import { PAGE_COMPONENT_BY_PATH, PageAccessService } from './page-access.service';

/** A login-response session, shaped like rwf_sp_getLoginSessionData output (ComponentList is a JSON string). */
function session(entries: any[] | string | null): string {
  const list = typeof entries === 'string' || entries === null ? entries : JSON.stringify(entries);
  return JSON.stringify({ LoginUser: { Code: '1', Text: 'u' }, CustomData: list === null ? {} : { ComponentList: list } });
}
const MOBILE = { NavManuHead: 5000, ParentComponentName: 'IonicApp',
  ComponentNames: 'CnlistPage, CnentryPage,GdmviewlistPage', ComponentDescriptions: 'CN, CN Entry, GDM', position: '1, 2, 3' };
const WEB = { NavManuHead: 1, ParentComponentName: 'Masters', ComponentNames: 'PartylistComponent', ComponentDescriptions: 'Party', position: '0' };

describe('PageAccessService', () => {
  let service: PageAccessService;
  beforeEach(() => { localStorage.clear(); service = TestBed.inject(PageAccessService); });
  afterEach(() => localStorage.clear());

  it('allows only components in the session ComponentList, case-insensitively', () => {
    localStorage.setItem('LegacySessionData', session([WEB, MOBILE]));
    expect(service.isAllowed('CnlistPage')).toBeTrue();
    expect(service.isAllowed('cnentrypage')).toBeTrue();
    expect(service.isAllowed('GdmviewlistPage')).toBeTrue();
    expect(service.isAllowed('DrslistPage')).toBeFalse();
    expect(service.isAllowed('PartylistComponent')).toBeTrue(); // web names do not hide anything, they simply match
  });

  it('does not control an empty component name or "n" (same as the web guard)', () => {
    localStorage.setItem('LegacySessionData', session([]));
    expect(service.isAllowed('')).toBeTrue();
    expect(service.isAllowed(undefined)).toBeTrue();
    expect(service.isAllowed('n')).toBeTrue();
  });

  it('fails closed when the list is missing, empty or unreadable', () => {
    for (const s of [session(null), session([]), session('not json'), '{bad', ''] as string[]) {
      if (s) localStorage.setItem('LegacySessionData', s); else localStorage.removeItem('LegacySessionData');
      expect(service.isAllowed('CnlistPage')).toBeFalse();
      expect(service.hasNoPages()).toBeTrue();
    }
  });

  it('accepts ComponentNames as an array and ComponentList as an already-parsed array', () => {
    localStorage.setItem('LegacySessionData', JSON.stringify({ CustomData: { ComponentList: [{ ComponentNames: ['VehiclePage', ' PartyPage '] }] } }));
    expect(service.isAllowed('vehiclepage')).toBeTrue();
    expect(service.isAllowed('PartyPage')).toBeTrue();
  });

  it('follows the session: a new login replaces the previous permissions', () => {
    localStorage.setItem('LegacySessionData', session([MOBILE]));
    expect(service.isAllowed('CnlistPage')).toBeTrue();
    localStorage.setItem('LegacySessionData', session([{ ...MOBILE, ComponentNames: 'DrslistPage' }]));
    expect(service.isAllowed('CnlistPage')).toBeFalse();
    expect(service.isAllowed('DrslistPage')).toBeTrue();
    localStorage.removeItem('LegacySessionData');
    expect(service.hasSession).toBeFalse();
    expect(service.isAllowed('DrslistPage')).toBeFalse();
  });

  it('keeps the same Set instance while the session is unchanged (cheap to call from templates)', () => {
    localStorage.setItem('LegacySessionData', session([MOBILE]));
    expect(service.allowedComponents()).toBe(service.allowedComponents());
  });

  it('maps app URLs to components; uncontrolled URLs are allowed', () => {
    localStorage.setItem('LegacySessionData', session([MOBILE]));
    expect(service.isUrlAllowed('/domain/CNList')).toBeTrue();
    expect(service.isUrlAllowed('/domain/CNList?search=1')).toBeTrue();
    expect(service.isUrlAllowed('/domain/GDMList')).toBeTrue();
    expect(service.isUrlAllowed('/domain/DRSList')).toBeFalse();
    expect(service.isUrlAllowed('/domain/home')).toBeTrue();
    expect(service.isUrlAllowed('/somewhere/else')).toBeTrue();
    expect(service.isUrlAllowed(undefined)).toBeTrue();
  });

  it('PAGE_COMPONENT_BY_PATH matches data.componentName of every real /domain route', () => {
    const children = domainRoutes[0].children ?? [];
    const real = new Map<string, string>();
    for (const r of children) {
      const name = r.data?.['componentName'] as string | undefined;
      if (r.path && name && r.data?.['bypass'] !== true) real.set(r.path.toLowerCase(), name);
    }
    expect(real.size).toBeGreaterThan(20);
    for (const [path, name] of real) expect(PAGE_COMPONENT_BY_PATH[path]).withContext(`route ${path}`).toBe(name);
    for (const path of Object.keys(PAGE_COMPONENT_BY_PATH)) expect(real.has(path)).withContext(`map entry ${path} has no route`).toBeTrue();
  });
});

describe('pageAccessGuard', () => {
  let toast: jasmine.Spy;
  const run = (data: any) => TestBed.runInInjectionContext(() => pageAccessGuard({ data } as any, {} as any));

  beforeEach(() => {
    localStorage.clear();
    toast = jasmine.createSpy('create').and.resolveTo({ present: () => Promise.resolve() });
    TestBed.configureTestingModule({ providers: [provideRouter([]), { provide: ToastController, useValue: { create: toast } }, LocalStorageService] });
  });
  afterEach(() => localStorage.clear());

  const url = (r: any) => TestBed.inject(Router).serializeUrl(r as UrlTree);

  it('sends a user with no session to login', () => {
    expect(url(run({ componentName: 'CnlistPage' }))).toBe('/auth/login');
  });
  it('always opens bypassed routes (Home) for a signed-in user, even with nothing assigned', () => {
    localStorage.setItem('LegacySessionData', session([]));
    expect(run({ componentName: 'HomeComponent', bypass: true })).toBeTrue();
  });
  it('opens an assigned page', () => {
    localStorage.setItem('LegacySessionData', session([MOBILE]));
    expect(run({ componentName: 'CnlistPage', bypass: false, title: 'CN List' })).toBeTrue();
    expect(toast).not.toHaveBeenCalled();
  });
  it('refuses an unassigned page: back to home with a message', () => {
    localStorage.setItem('LegacySessionData', session([MOBILE]));
    expect(url(run({ componentName: 'DrslistPage', bypass: false, title: 'DRS List' }))).toBe('/domain/home');
    expect(toast).toHaveBeenCalled();
    expect(toast.calls.mostRecent().args[0].message).toContain('DRS List');
  });
});
