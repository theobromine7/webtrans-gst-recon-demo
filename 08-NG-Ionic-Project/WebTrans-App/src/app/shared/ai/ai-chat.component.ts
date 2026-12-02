import { CommonModule } from '@angular/common';
import {
  AfterViewInit, Component, ElementRef, EventEmitter, Input, OnDestroy, Output,
  ViewChild, effect, inject, signal,
} from '@angular/core';
import { FormsModule } from '@angular/forms';
import { IonIcon } from '@ionic/angular';
import { addIcons } from 'ionicons';
import {
  addOutline, timeOutline, closeOutline, sendOutline, copyOutline, refreshOutline,
  sparklesOutline, trashOutline, chatbubblesOutline, chevronBackOutline, micOutline, attachOutline,
  lockClosedOutline, arrowUpOutline, createOutline,
} from 'ionicons/icons';
import { Keyboard } from '@capacitor/keyboard';
import { Capacitor } from '@capacitor/core';
import { AiFeatureConfigService } from 'src/framework/ai/ai-feature-config.service';
import { featuresService } from 'src/framework/core/features.service';
import { AiChatService } from 'src/framework/ai/chat/ai-chat.service';
import { DEFAULT_SUGGESTED_PROMPTS, SuggestedPrompt } from 'src/framework/ai/chat/ai-chat.model';
import { AiMarkdownPipe } from 'src/framework/ai/chat/markdown.pipe';
import { AiResultComponent } from './ai-result.component';

type ChatView = 'chat' | 'history';

/**
 * Claude-inspired chat surface. A full-height overlay that slides up over the app. It is
 * rendered by the launcher only when the chat feature is enabled, and controlled with the
 * `open` input. All conversation state lives in AiChatService; this component is presentation
 * + input handling (auto-scroll, copy, retry, suggested prompts, keyboard insets).
 */
@Component({
  selector: 'app-ai-chat',
  standalone: true,
  imports: [CommonModule, FormsModule, IonIcon, AiMarkdownPipe, AiResultComponent],
  templateUrl: './ai-chat.component.html',
  styleUrls: ['./ai-chat.component.scss'],
})
export class AiChatComponent implements AfterViewInit, OnDestroy {
  private readonly chat = inject(AiChatService);
  private readonly aiConfig = inject(AiFeatureConfigService);
  private readonly features = inject(featuresService);

  /** Rotating status lines shown while the assistant works (reference-style narration). */
  private static readonly THINK_LABELS = [
    'Reading your request…',
    'Checking your branch records…',
    'Pulling the figures…',
    'Putting it together…',
  ];

  @Input() set open(value: boolean) {
    const was = this._open();
    this._open.set(value);
    if (value && !was) this.onOpened();
  }
  get open(): boolean { return this._open(); }
  @Output() readonly closed = new EventEmitter<void>();

  @ViewChild('scrollArea') private scrollArea?: ElementRef<HTMLElement>;
  @ViewChild('composer') private composer?: ElementRef<HTMLTextAreaElement>;

  private readonly _open = signal(false);
  readonly view = signal<ChatView>('chat');
  readonly draft = signal('');
  readonly keyboardInset = signal(0);

  // Service state (exposed for the template)
  readonly messages = this.chat.messages;
  readonly conversations = this.chat.conversations;
  readonly sending = this.chat.sending;
  readonly loadingMessages = this.chat.loadingMessages;
  readonly loadingConversations = this.chat.loadingConversations;
  readonly activeId = this.chat.activeId;

  readonly assistantName = this.aiConfig.assistantName;
  readonly historyEnabled = this.chat.hasHistoryEnabled;
  readonly attachEnabled = signal(false);

  // Thinking-state narration
  readonly elapsed = signal(0);
  readonly thinkingLabel = signal(AiChatComponent.THINK_LABELS[0]);

  private keyboardHandles: Array<{ remove: () => Promise<void> }> = [];
  private thinkTimer?: ReturnType<typeof setInterval>;
  /** When the sheet last opened. Used to swallow the "ghost click" that a tap-to-open emits. */
  private openedAt = 0;

  constructor() {
    addIcons({
      addOutline, timeOutline, closeOutline, sendOutline, copyOutline, refreshOutline,
      sparklesOutline, trashOutline, chatbubblesOutline, chevronBackOutline, micOutline, attachOutline,
      lockClosedOutline, arrowUpOutline, createOutline,
    });
    // Auto-scroll to the newest message whenever the list changes while open.
    effect(() => {
      this.messages();
      this.sending();
      if (this._open() && this.view() === 'chat') this.scrollToBottomSoon();
    });
    // Drive the "thinking" narration (elapsed seconds + rotating status) while a reply is pending.
    effect(() => {
      if (this.sending()) this.startThinking();
      else this.stopThinking();
    });
  }

  private startThinking(): void {
    if (this.thinkTimer) return;
    this.elapsed.set(0);
    this.thinkingLabel.set(AiChatComponent.THINK_LABELS[0]);
    this.thinkTimer = setInterval(() => {
      const next = this.elapsed() + 1;
      this.elapsed.set(next);
      const labels = AiChatComponent.THINK_LABELS;
      this.thinkingLabel.set(labels[Math.min(Math.floor(next / 3), labels.length - 1)]);
    }, 1000);
  }

  private stopThinking(): void {
    if (this.thinkTimer) { clearInterval(this.thinkTimer); this.thinkTimer = undefined; }
    this.elapsed.set(0);
  }

  ngAfterViewInit(): void {
    if (Capacitor.isNativePlatform()) {
      Keyboard.addListener('keyboardWillShow', (info) => this.keyboardInset.set(info.keyboardHeight || 0))
        .then((h) => this.keyboardHandles.push(h)).catch(() => undefined);
      Keyboard.addListener('keyboardWillHide', () => this.keyboardInset.set(0))
        .then((h) => this.keyboardHandles.push(h)).catch(() => undefined);
    }
  }

  ngOnDestroy(): void {
    this.keyboardHandles.forEach((h) => void h.remove());
    this.stopThinking();
  }

  get suggestedPrompts(): SuggestedPrompt[] {
    const fromConfig = this.aiConfig.getFeatureSetting<SuggestedPrompt[] | null>('chatAssistant', 'suggestedPrompts', null);
    return Array.isArray(fromConfig) && fromConfig.length ? fromConfig : [...DEFAULT_SUGGESTED_PROMPTS];
  }

  get isEmpty(): boolean { return this.messages().length === 0; }

  private onOpened(): void {
    this.openedAt = Date.now();
    this.attachEnabled.set(this.aiConfig.getFeatureSetting<boolean>('chatAssistant', 'fileAttachment', false) === true);
    this.view.set('chat');
    if (this.historyEnabled()) void this.chat.loadConversations();
    this.scrollToBottomSoon();
  }

  /**
   * Backdrop tap handler. On touch, a tap that opens the sheet (via the launcher bubble) is
   * immediately followed by a synthetic "ghost click" that lands on this backdrop — which would
   * close the sheet the instant it opened (the "can only open with a long-press" bug). Ignore any
   * backdrop click within a short window of opening; genuine dismiss taps come later.
   */
  onBackdrop(): void {
    if (Date.now() - this.openedAt < 450) return;
    this.close();
  }

  // ---- actions --------------------------------------------------------------------------------

  close(): void { this._open.set(false); this.closed.emit(); }

  newChat(): void {
    this.chat.startNewConversation();
    this.view.set('chat');
    this.focusComposerSoon();
  }

  toggleHistory(): void {
    if (!this.historyEnabled()) return;
    if (this.view() === 'history') { this.view.set('chat'); return; }
    void this.chat.loadConversations();
    this.view.set('history');
  }

  async openConversation(id: string): Promise<void> {
    this.view.set('chat');
    await this.chat.openConversation(id);
    this.scrollToBottomSoon();
  }

  async deleteConversation(id: string, event: Event): Promise<void> {
    event.stopPropagation();
    await this.chat.deleteConversation(id);
  }

  async send(): Promise<void> {
    const text = this.draft().trim();
    if (!text || this.sending()) return;
    this.draft.set('');
    this.resetComposerHeight();
    await this.chat.sendMessage(text);
  }

  usePrompt(prompt: string): void {
    this.draft.set(prompt);
    void this.send();
  }

  async retry(): Promise<void> { await this.chat.retryLast(); }

  /** Put a past question back into the composer to tweak and re-send. */
  editMessage(content: string): void {
    this.draft.set(content);
    setTimeout(() => {
      const el = this.composer?.nativeElement;
      if (el) { el.focus(); el.style.height = 'auto'; el.style.height = Math.min(el.scrollHeight, 140) + 'px'; }
    }, 60);
  }

  /** Re-ask a question in place: drops it and everything after, then sends it again for a fresh answer. */
  async regenerate(messageId: string): Promise<void> {
    if (this.sending()) return;
    await this.chat.regenerate(messageId);
  }

  async copy(text: string): Promise<void> {
    try {
      if (navigator?.clipboard?.writeText) { await navigator.clipboard.writeText(text); }
      else {
        const ta = document.createElement('textarea');
        ta.value = text; ta.style.position = 'fixed'; ta.style.opacity = '0';
        document.body.appendChild(ta); ta.select(); document.execCommand('copy'); ta.remove();
      }
      void this.features.presentToast('Copied', 'short', 'bottom');
    } catch { void this.features.presentErrorToast('Could not copy'); }
  }

  // ---- composer behaviour ---------------------------------------------------------------------

  onComposerInput(event: Event): void {
    const el = event.target as HTMLTextAreaElement;
    this.draft.set(el.value);
    el.style.height = 'auto';
    el.style.height = Math.min(el.scrollHeight, 140) + 'px';
  }

  onComposerKeydown(event: KeyboardEvent): void {
    // Enter sends on non-touch (hardware keyboard); Shift+Enter always inserts a newline.
    if (event.key === 'Enter' && !event.shiftKey && !Capacitor.isNativePlatform()) {
      event.preventDefault();
      void this.send();
    }
  }

  trackMessage = (_: number, m: { id: string }) => m.id;
  trackConversation = (_: number, c: { id: string }) => c.id;

  private resetComposerHeight(): void {
    const el = this.composer?.nativeElement;
    if (el) el.style.height = 'auto';
  }

  private focusComposerSoon(): void {
    setTimeout(() => this.composer?.nativeElement?.focus(), 80);
  }

  private scrollToBottomSoon(): void {
    setTimeout(() => {
      const el = this.scrollArea?.nativeElement;
      if (el) el.scrollTop = el.scrollHeight;
    }, 40);
  }
}
