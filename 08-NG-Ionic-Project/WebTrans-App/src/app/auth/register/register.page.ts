import { CommonModule } from '@angular/common';
import { Component, OnDestroy, OnInit, inject, signal } from '@angular/core';
import { Keyboard } from '@capacitor/keyboard';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { IonButton, IonContent, IonIcon, IonInput, IonSpinner } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { arrowForward, keyOutline } from 'ionicons/icons';
import { ClientLogoComponent } from 'src/app/shared/client-logo.component';
import { ClientConfigService } from 'src/framework/core/client-config.service';
import { ClientRegistrationService } from 'src/framework/core/client-registration.service';
import { featuresService } from 'src/framework/core/features.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { AiFeatureConfigService } from 'src/framework/ai/ai-feature-config.service';

@Component({
  selector: 'app-register',
  templateUrl: './register.page.html',
  styleUrls: ['../login/login.page.scss', './register.page.scss'],
  standalone: true,
  imports: [CommonModule, FormsModule, IonContent, IonInput, IonButton, IonIcon, IonSpinner, ClientLogoComponent],
})
export class RegisterPage implements OnInit, OnDestroy {
  private registration = inject(ClientRegistrationService);
  private storage = inject(LocalStorageService);
  private features = inject(featuresService);
  private aiConfig = inject(AiFeatureConfigService);
  private router = inject(Router);
  readonly config = inject(ClientConfigService);

  code = '';
  readonly loading = signal(false);
  readonly error = signal('');

  /** Fixed 'Powered by' mark: a static bundled file, never from the API, config or cache. */
  readonly poweredByLogo = 'assets/icon/rafai-logo.jpg';
  readonly keyboardOpen = signal(false);
  readonly inputFocused = signal(false);
  private tallestViewport = window.innerHeight;
  private keyboardHandles: Array<{ remove: () => Promise<void> }> = [];
  /* Android resizes the WebView when the keyboard opens (visualViewport does not change), so compare the window
     height with the tallest one seen. */
  private viewportListener = () => {
    this.tallestViewport = Math.max(this.tallestViewport, window.innerHeight);
    const vv = window.visualViewport;
    this.keyboardOpen.set(window.innerHeight < this.tallestViewport * 0.8 || (!!vv && vv.height < window.innerHeight * 0.75));
  };

  constructor() { addIcons({ arrowForward, keyOutline }); }

  ngOnInit(): void {
    // Hide the Powered-by mark while the keyboard is up so it never overlaps the input or the button.
    Keyboard.addListener('keyboardWillShow', () => this.keyboardOpen.set(true)).then(h => this.keyboardHandles.push(h)).catch(() => undefined);
    Keyboard.addListener('keyboardWillHide', () => this.keyboardOpen.set(false)).then(h => this.keyboardHandles.push(h)).catch(() => undefined);
    window.visualViewport?.addEventListener('resize', this.viewportListener);
    window.addEventListener('resize', this.viewportListener);
  }

  ngOnDestroy(): void {
    this.keyboardHandles.forEach(h => void h.remove());
    window.visualViewport?.removeEventListener('resize', this.viewportListener);
    window.removeEventListener('resize', this.viewportListener);
  }

  async register(): Promise<void> {
    if (this.loading()) return;
    this.error.set('');
    this.loading.set(true);
    try {
      const saved = await this.registration.register(this.code, async () => {
        // A different client: drop its session, saved credentials and scanner drafts first,
        // and clear the previous client's AI config + chat so nothing leaks into the new session.
        this.storage.clearData();
        await this.aiConfig.clear();
      });
      void this.features.presentSuccessToast(`Registered for ${saved.clientName || saved.clientCode}`);
      await this.router.navigateByUrl('/auth/login', { replaceUrl: true });
    } catch (err: any) {
      this.error.set(err?.message || 'Unable to register. Please try again.');
    } finally {
      this.loading.set(false);
    }
  }

  cancel(): void {
    void this.router.navigateByUrl(this.storage.getSessionData() ? '/domain/home' : '/auth/login', { replaceUrl: true });
  }
}
