import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { TestBed } from '@angular/core/testing';
import { Router, provideRouter } from '@angular/router';
import { provideIonicAngular } from '@ionic/angular';
import { Preferences } from '@capacitor/preferences';
import { environment } from 'src/environments/environment';
import { ClientConfigService } from 'src/framework/core/client-config.service';
import { featuresService } from 'src/framework/core/features.service';
import { RegisterPage } from './register.page';

// Fixture only: the sample resolve response for ANVITA@23.
const SAMPLE = {
  clientCode: 'ANVITA@23', clientName: 'ANVITA', serviceUrl: 'http://svc.example.test:8989/NG',
  logoUrl: '', podApiUrl: 'http://pod.example.test/', googleDrivePodUrl: '', latestAppVersion: '11', forceUpdate: false,
};
const wait = (ms: number) => new Promise(r => setTimeout(r, ms));

describe('RegisterPage', () => {
  let page: RegisterPage;
  let http: HttpTestingController;
  let config: ClientConfigService;
  let navigate: jasmine.Spy;
  let toast: jasmine.Spy;

  beforeEach(async () => {
    localStorage.clear();
    await Preferences.clear();
    toast = jasmine.createSpy('presentSuccessToast').and.resolveTo();
    TestBed.configureTestingModule({
      imports: [RegisterPage],
      providers: [provideHttpClient(), provideHttpClientTesting(), provideRouter([]), provideIonicAngular(),
        { provide: featuresService, useValue: { presentSuccessToast: toast } }],
    });
    http = TestBed.inject(HttpTestingController);
    config = TestBed.inject(ClientConfigService);
    navigate = spyOn(TestBed.inject(Router), 'navigateByUrl').and.resolveTo(true);
    page = TestBed.createComponent(RegisterPage).componentInstance;
  });

  afterEach(() => http.verify());

  const url = () => environment.registrationApiUrl;

  it('rejects an empty code without calling the server', async () => {
    page.code = '   ';
    await page.register();
    expect(page.error()).toBe('Please enter your registration code.');
    http.expectNone(url());
    expect(navigate).not.toHaveBeenCalled();
  });

  it('registers: posts the trimmed code, stores the client, toasts and goes to login', async () => {
    page.code = '  ANVITA@23 ';
    const done = page.register();
    expect(page.loading()).toBeTrue();
    const req = http.expectOne(url());
    expect(req.request.method).toBe('POST');
    expect(req.request.body).toEqual({ code: 'ANVITA@23' });
    req.flush(SAMPLE);
    await done;
    expect(page.loading()).toBeFalse();
    expect(page.error()).toBe('');
    expect(config.apiUrl).toBe('http://svc.example.test:8989/NG/');
    expect(config.clientName()).toBe('ANVITA');
    expect(toast).toHaveBeenCalled();
    expect(navigate).toHaveBeenCalledWith('/auth/login', { replaceUrl: true });
  });

  const failWith = async (status: number, statusText: string, attempts = 1) => {
    page.code = 'BAD';
    const done = page.register();
    for (let i = 0; i < attempts; i++) {
      http.expectOne(url()).flush(null, { status, statusText });
      if (i < attempts - 1) await wait(450);
    }
    await done;
    expect(navigate).not.toHaveBeenCalled();
    expect(config.isRegistered()).toBeFalse();
    expect(page.loading()).toBeFalse();
  };

  it('unknown code (404) -> Invalid registration code, no retry', async () => {
    await failWith(404, 'Not Found');
    expect(page.error()).toBe('Invalid registration code.');
  });
  it('bad code format (400) -> Invalid registration code, no retry', async () => {
    await failWith(400, 'Bad Request');
    expect(page.error()).toBe('Invalid registration code.');
  });
  it('inactive client (403) -> inactive message', async () => {
    await failWith(403, 'Forbidden');
    expect(page.error()).toBe('This client is inactive. Please contact support.');
  });
  it('rate limited (429) -> wait message', async () => {
    await failWith(429, 'Too Many Requests');
    expect(page.error()).toContain('Too many attempts');
  });
  it('server error (500) -> retried once, then server message', async () => {
    await failWith(500, 'Server Error', 2);
    expect(page.error()).toContain('registration server had a problem');
  });
  it('network failure -> retried once, then connection message', async () => {
    page.code = 'ANVITA@23';
    const done = page.register();
    http.expectOne(url()).error(new ProgressEvent('error'));
    await wait(450);
    http.expectOne(url()).error(new ProgressEvent('error'));
    await done;
    expect(page.error()).toContain('Cannot reach the registration server');
    expect(config.isRegistered()).toBeFalse();
  });
  it('a transient failure followed by success still registers', async () => {
    page.code = 'ANVITA@23';
    const done = page.register();
    http.expectOne(url()).flush(null, { status: 503, statusText: 'Unavailable' });
    await wait(450);
    http.expectOne(url()).flush(SAMPLE);
    await done;
    expect(config.isRegistered()).toBeTrue();
  });
  it('malformed response (no serviceUrl) -> incomplete message, nothing stored', async () => {
    page.code = 'ANVITA@23';
    const done = page.register();
    http.expectOne(url()).flush({ ...SAMPLE, serviceUrl: null });
    await done;
    expect(page.error()).toContain('incomplete');
    expect(config.isRegistered()).toBeFalse();
    expect(navigate).not.toHaveBeenCalled();
  });
  it('non-http service URL is treated as malformed', async () => {
    page.code = 'ANVITA@23';
    const done = page.register();
    http.expectOne(url()).flush({ ...SAMPLE, serviceUrl: 'ftp://x/' });
    await done;
    expect(page.error()).toContain('incomplete');
  });

  it('registering a different code clears the old session first; the same code only refreshes', async () => {
    await config.save({ ...SAMPLE, logoImage: '' });
    localStorage.setItem('LegacySessionData', '{"x":1}');

    page.code = 'ANVITA@23';
    let done = page.register();
    http.expectOne(url()).flush(SAMPLE);
    await done;
    expect(localStorage.getItem('LegacySessionData')).toBe('{"x":1}');

    page.code = 'OTHER';
    done = page.register();
    http.expectOne(url()).flush({ ...SAMPLE, clientCode: 'OTHER', clientName: 'Other Co', serviceUrl: 'http://other.example.test/' });
    await done;
    expect(localStorage.getItem('LegacySessionData')).toBeNull();
    expect(config.clientCode()).toBe('OTHER');
    expect(config.apiUrl).toBe('http://other.example.test/');
  });
});
