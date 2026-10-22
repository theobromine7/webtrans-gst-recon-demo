import { Component, OnInit } from '@angular/core';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { IntegratedNavService } from './integrated-nav.service';

@Component({
  selector: 'app-integrated',
  templateUrl: './integrated.component.html',
  styleUrls: ['./integrated.component.css'],
})
export class IntegratedComponent implements OnInit {
  integratedAppUrl!: SafeResourceUrl;
  sessionId: string | null = null;

  constructor(
    private navService: IntegratedNavService,
    private sanitizer: DomSanitizer
  ) {}

  private normalizeLegacyUrl(src: string): string {
    if (!src) {
      return src;
    }

    // Preserve absolute URLs already targeting a host.
    if (/^(https?:)?\/\//.test(src)) {
      return src;
    }

    // Use SUB_legacyBasePath only when it is explicitly present and not empty.
    const metaBasePath = this.getMetaTagContent('SUB_legacyBasePath');
    const basePath = metaBasePath && metaBasePath.length > 0 ? metaBasePath : '';

    if (!basePath) {
      return src.startsWith('/') ? src : '/' + src.replace(/^\/+/, '');
    }

    const normalizedBasePath = basePath.replace(/\/+$/, '');
    const normalizedSrc = src.replace(/^\/+/, '');
    return `${normalizedBasePath}/${normalizedSrc}`;
  }

  private getMetaTagContent(property: string): string | null {
    const metaTag = document.querySelector(`meta[property="${property}"]`);
    return metaTag ? metaTag.getAttribute('content') : null;
  }

  ngOnInit(): void {
    // If service is empty, try to load from localStorage
    if (!this.navService.src) {
      this.navService.loadFromStorage();
    }
    if (!this.navService.src) {
      console.warn('Integrated data missing. Possibly page refreshed.');
      return;
    }

    const normalizedSrc = this.normalizeLegacyUrl(this.navService.src);

    // Optional: append sessionId to URL
    let finalUrl = normalizedSrc;
    if (this.navService.sessionId) {
      const separator = finalUrl.includes('?') ? '&' : '?';
      finalUrl += `${separator}LegacySessionId=${encodeURIComponent(
        this.navService.sessionId,
      )}`;
    }

    this.integratedAppUrl =
      this.sanitizer.bypassSecurityTrustResourceUrl(finalUrl);

    this.sessionId = this.navService.sessionId;

    // Optional cleanup after use
    //this.navService.clear();
  }
}
