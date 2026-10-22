import { Preferences } from '@capacitor/preferences';
import { ClientConfigService, normaliseServiceUrl, sniffImageMime } from './client-config.service';
import { LocalStorageService } from './localstorage.service';
import { environment } from 'src/environments/environment';

// Fixture only: the sample registration response for ANVITA@23 (never used by app code).
const SAMPLE = {
  clientCode: 'ANVITA@23', clientName: 'ANVITA', serviceUrl: ' http://svc.example.test:8989/NG// ',
  logoImage: 'https://cdn.example.test/anvita.png', podApiUrl: 'http://pod.example.test/', googleDrivePodUrl: 'http://gd.example.test/',
  latestApkVersion: '11', isForceUpdate: true,
};

describe('ClientConfigService', () => {
  let service: ClientConfigService;
  let fetchSpy: jasmine.Spy;
  let previousLocalApiBaseUrl: string;

  const okLogo = () => fetchSpy.and.resolveTo(new Response(new Blob([new Uint8Array([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13])], { type: 'image/png' })));

  beforeEach(async () => {
    previousLocalApiBaseUrl = environment.localApiBaseUrl;
    environment.localApiBaseUrl = '';
    localStorage.clear();
    await Preferences.clear(); // test-only reset of the web fallback store
    service = new ClientConfigService();
    fetchSpy = spyOn(window, 'fetch');
    okLogo();
  });

  afterEach(() => { environment.localApiBaseUrl = previousLocalApiBaseUrl; });

  it('uses the registered hosted API even when a local override is configured', async () => {
    await service.save(SAMPLE);
    environment.localApiBaseUrl = '/local-api/';
    expect(service.apiUrl).toBe('http://svc.example.test:8989/NG/');
    expect(service.current?.serviceUrl).toBe('http://svc.example.test:8989/NG/');
  });

  describe('normaliseServiceUrl', () => {
    it('trims and keeps exactly one trailing slash', () => {
      expect(normaliseServiceUrl(' http://h/NG ')).toBe('http://h/NG/');
      expect(normaliseServiceUrl('http://h/NG///')).toBe('http://h/NG/');
      expect(normaliseServiceUrl('https://h:8080')).toBe('https://h:8080/');
    });
    it('rejects empty and non-http(s) values', () => {
      for (const bad of ['', '   ', null, undefined, 'ftp://h/', 'javascript:alert(1)', 'h/NG', 'http://']) {
        expect(normaliseServiceUrl(bad)).toBe('', String(bad));
      }
    });
  });

  it('starts unregistered with an empty apiUrl and the bundled logo', () => {
    expect(service.isRegistered()).toBeFalse();
    expect(service.apiUrl).toBe('');
    expect(service.logoSrc()).toBe(service.fallbackLogo);
  });

  it('saves a normalised registration and exposes it', async () => {
    await service.save(SAMPLE);
    expect(service.isRegistered()).toBeTrue();
    expect(service.apiUrl).toBe('http://svc.example.test:8989/NG/');
    expect(service.clientName()).toBe('ANVITA');
    expect(service.clientCode()).toBe('ANVITA@23');
    expect(service.podApiUrl).toBe('http://pod.example.test/');
    expect(service.googleDrivePodUrl).toBe('http://gd.example.test/');
    expect(service.latestApkVersion).toBe('11');
    expect(service.isForceUpdate).toBeTrue();
    expect(service.current?.registeredAt).toBeTruthy();
  });

  it('refuses a registration without a usable service URL and stores nothing', async () => {
    await expectAsync(service.save({ ...SAMPLE, serviceUrl: '' })).toBeRejected();
    await expectAsync(service.save({ ...SAMPLE, serviceUrl: 'ftp://x/' })).toBeRejected();
    expect(service.isRegistered()).toBeFalse();
    expect((await Preferences.keys()).keys.filter(k => k.startsWith('webtrans.client.'))).toEqual([]);
  });

  it('persists across a restart (fresh instance + init)', async () => {
    await service.save(SAMPLE);
    const restarted = new ClientConfigService();
    expect(restarted.isRegistered()).toBeFalse();
    await restarted.init();
    expect(restarted.isRegistered()).toBeTrue();
    expect(restarted.apiUrl).toBe('http://svc.example.test:8989/NG/');
    expect(restarted.logoSrc()).toBe(service.logoSrc());
  });

  it('survives LocalStorageService.clearData (what logout calls)', async () => {
    await service.save(SAMPLE);
    localStorage.setItem('LegacySessionData', '{}');
    new LocalStorageService().clearData();
    expect(localStorage.getItem('LegacySessionData')).toBeNull();
    const restarted = new ClientConfigService();
    await restarted.init();
    expect(restarted.isRegistered()).toBeTrue();
  });

  it('clear() removes the registration and the cached logo', async () => {
    await service.save(SAMPLE);
    await service.clear();
    expect(service.isRegistered()).toBeFalse();
    const restarted = new ClientConfigService();
    await restarted.init();
    expect(restarted.isRegistered()).toBeFalse();
    expect(restarted.logoSrc()).toBe(restarted.fallbackLogo);
  });

  describe('sniffImageMime', () => {
    it('accepts png, jpeg and webp by magic bytes', () => {
      expect(sniffImageMime(new Uint8Array([137, 80, 78, 71, 13, 10, 26, 10, 0]))).toBe('image/png');
      expect(sniffImageMime(new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 0]))).toBe('image/jpeg');
      expect(sniffImageMime(new TextEncoder().encode('RIFF1234WEBPVP8 '))).toBe('image/webp');
    });
    it('rejects svg, html and empty data', () => {
      expect(sniffImageMime(new TextEncoder().encode('<svg xmlns="http://www.w3.org/2000/svg"></svg>'))).toBe('');
      expect(sniffImageMime(new TextEncoder().encode('<!doctype html><html></html>'))).toBe(''); 
      expect(sniffImageMime(new Uint8Array([]))).toBe('');
    });
  });

  describe('logo', () => {
    it('rejects an SVG served as image/png (sniffs bytes, not Content-Type)', async () => {
      fetchSpy.and.resolveTo(new Response(new Blob(['<svg xmlns="http://www.w3.org/2000/svg"/>'], { type: 'image/png' })));
      await service.save(SAMPLE);
      expect(service.logoSrc()).toBe('https://cdn.example.test/anvita.png');
    });
    it('rejects an image over 2 MB', async () => {
      const big = new Uint8Array(2 * 1024 * 1024 + 10); big.set([137, 80, 78, 71, 13, 10, 26, 10]);
      fetchSpy.and.resolveTo(new Response(new Blob([big], { type: 'image/png' })));
      await service.save(SAMPLE);
      expect(service.logoSrc()).toBe('https://cdn.example.test/anvita.png');
    });
    it('shows the neutral mark, not a client logo, when unregistered', () => {
      expect(service.hasClientLogo()).toBeFalse();
      expect(service.logoSrc()).toBe(service.fallbackLogo);
    });
    it('clear() returns to the neutral mark and drops the icon', async () => {
      await service.save(SAMPLE);
      await service.clear();
      expect(service.logoSrc()).toBe(service.fallbackLogo);
      expect(service.iconDataUrl()).toBe('');
    });
    it('downloads once and serves the cached copy first', async () => {
      await service.save(SAMPLE);
      expect(service.logoSrc().startsWith('data:image/png')).toBeTrue();
      expect(fetchSpy).toHaveBeenCalledTimes(1);
      await service.save({ ...SAMPLE, clientName: 'ANVITA 2' }); // same logo url: no re-download
      expect(fetchSpy).toHaveBeenCalledTimes(1);
    });
    it('re-downloads when the logo URL changes', async () => {
      await service.save(SAMPLE);
      await service.save({ ...SAMPLE, logoImage: 'https://cdn.example.test/other.png' });
      expect(fetchSpy).toHaveBeenCalledTimes(2);
    });
    it('falls back to the remote URL when the download fails, without failing registration', async () => {
      fetchSpy.and.rejectWith(new TypeError('Failed to fetch'));
      await service.save(SAMPLE);
      expect(service.isRegistered()).toBeTrue();
      expect(service.logoSrc()).toBe('https://cdn.example.test/anvita.png');
    });
    it('treats a 404 or non-image body as no cache', async () => {
      fetchSpy.and.resolveTo(new Response('nope', { status: 404 }));
      await service.save(SAMPLE);
      expect(service.logoSrc()).toBe('https://cdn.example.test/anvita.png');
    });
    it('uses the bundled mark when the client has no logo', async () => {
      await service.save({ ...SAMPLE, logoImage: '' });
      expect(fetchSpy).not.toHaveBeenCalled();
      expect(service.logoSrc()).toBe(service.fallbackLogo);
    });
  });
});

