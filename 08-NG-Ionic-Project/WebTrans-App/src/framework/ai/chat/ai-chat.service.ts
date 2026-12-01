import { Injectable, Signal, computed, inject, signal } from '@angular/core';
import { Preferences } from '@capacitor/preferences';
import { environment } from 'src/environments/environment';
import { ClientConfigService } from 'src/framework/core/client-config.service';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { RestApiService } from 'src/services/api.service';
import { AiFeatureConfigService } from '../ai-feature-config.service';
import { ChatMessage, Conversation } from './ai-chat.model';

/** Dispatcher contract for AI chat. See docs/ai-platform-contract.md. */
const AI_COMPONENT_ID = 'LGT_AI';
const CTX_LIST = 'getConversations';
const CTX_CREATE = 'createConversation';
const CTX_MESSAGES = 'getMessages';
const CTX_SEND = 'sendMessage';
const CTX_DELETE = 'deleteConversation';

/** Local dev-fallback store (per client + user). Only used when the backend is unreachable in dev. */
const MOCK_KEY_PREFIX = 'webtrans.ai.chat.mock.';

/**
 * AI chat conversations and messages.
 *
 * Talks to the backend through the existing UiFlowDispatcher (ComponentId LGT_AI), which
 * identifies the authenticated user and client SERVER-SIDE from the session - the app never
 * sends a trusted user id, so one client/user can't read another's history.
 *
 * Frontend-first: while the LGT_AI backend is not yet deployed, a local dev fallback (in
 * Capacitor Preferences, scoped to the active client+user) keeps the UI fully usable. The
 * fallback is only reached in non-production builds and only when a dispatcher call fails.
 */
@Injectable({ providedIn: 'root' })
export class AiChatService {
  private readonly api = inject(RestApiService);
  private readonly clientConfig = inject(ClientConfigService);
  private readonly storage = inject(LocalStorageService);
  private readonly aiConfig = inject(AiFeatureConfigService);

  private readonly _conversations = signal<Conversation[]>([]);
  private readonly _messages = signal<ChatMessage[]>([]);
  private readonly _activeId = signal<string | null>(null);
  private readonly _loadingConversations = signal(false);
  private readonly _loadingMessages = signal(false);
  private readonly _sending = signal(false);

  readonly conversations: Signal<Conversation[]> = this._conversations.asReadonly();
  readonly messages: Signal<ChatMessage[]> = this._messages.asReadonly();
  readonly activeId = this._activeId.asReadonly();
  readonly loadingConversations = this._loadingConversations.asReadonly();
  readonly loadingMessages = this._loadingMessages.asReadonly();
  readonly sending = this._sending.asReadonly();
  readonly hasHistoryEnabled = computed(() =>
    this.aiConfig.getFeatureSetting('chatAssistant', 'chatHistory', true) === true);

  private get devFallback(): boolean {
    return !environment.production && (environment as any).aiDevConfig != null;
  }

  // ---- conversation list --------------------------------------------------------------------

  async loadConversations(): Promise<void> {
    this._loadingConversations.set(true);
    try {
      const rows = await this.call<Conversation[]>(CTX_LIST, {}, 'Conversations')
        .catch(async (err) => { if (this.devFallback) return this.mockList(); throw err; });
      this._conversations.set(this.sortConversations(rows ?? []));
    } catch {
      this._conversations.set([]);
    } finally {
      this._loadingConversations.set(false);
    }
  }

  /** Start a fresh, empty conversation in memory. It is persisted on the first send. */
  startNewConversation(): void {
    this._activeId.set(null);
    this._messages.set([]);
  }

  async openConversation(id: string): Promise<void> {
    this._activeId.set(id);
    this._messages.set([]);
    this._loadingMessages.set(true);
    try {
      const rows = await this.call<ChatMessage[]>(CTX_MESSAGES, { ConversationId: id }, 'Messages')
        .catch(async (err) => { if (this.devFallback) return this.mockMessages(id); throw err; });
      this._messages.set((rows ?? []).map((m) => ({ ...m, status: m.status ?? 'done' })));
    } catch {
      this._messages.set([]);
    } finally {
      this._loadingMessages.set(false);
    }
  }

  async deleteConversation(id: string): Promise<void> {
    try {
      await this.call(CTX_DELETE, { ConversationId: id }, undefined)
        .catch(async (err) => { if (this.devFallback) return this.mockDelete(id); throw err; });
    } finally {
      this._conversations.update((list) => list.filter((c) => c.id !== id));
      if (this._activeId() === id) this.startNewConversation();
    }
  }

  // ---- messaging ----------------------------------------------------------------------------

  /**
   * Sends a user message and appends the assistant reply. Optimistically adds the user
   * message and a placeholder, then fills in the reply (or an error state the UI can retry).
   */
  async sendMessage(text: string): Promise<void> {
    const content = (text ?? '').trim();
    if (!content || this._sending()) return;

    const conversationId = this._activeId() ?? (await this.ensureConversation(content));
    const now = new Date().toISOString();
    const userMsg: ChatMessage = {
      id: this.localId('u'), conversationId, role: 'user', content, createdAt: now, status: 'done',
    };
    const placeholder: ChatMessage = {
      id: this.localId('a'), conversationId, role: 'assistant', content: '', createdAt: now, status: 'sending',
    };
    this._messages.update((m) => [...m, userMsg, placeholder]);
    this._sending.set(true);

    try {
      const reply = await this.call<ChatMessage>(CTX_SEND, { ConversationId: conversationId, Message: content }, 'Message')
        .catch(async (err) => { if (this.devFallback) return this.mockReply(conversationId, content); throw err; });
      this._messages.update((list) => list.map((m) =>
        m.id === placeholder.id
          ? { ...m, content: reply?.content ?? '', id: reply?.id ?? m.id, status: 'done', createdAt: reply?.createdAt ?? m.createdAt, data: reply?.data }
          : m));
      this.touchConversation(conversationId, content);
    } catch (err: any) {
      this._messages.update((list) => list.map((m) =>
        m.id === placeholder.id
          ? { ...m, status: 'error', error: typeof err === 'string' ? err : (err?.message || 'Could not reach the assistant. Please retry.') }
          : m));
    } finally {
      this._sending.set(false);
    }
  }

  /** Regenerate a specific question in place: drop it and everything after, then re-send it. */
  async regenerate(userMessageId: string): Promise<void> {
    if (this._sending()) return;
    const list = this._messages();
    const idx = list.findIndex((m) => m.id === userMessageId);
    if (idx < 0 || list[idx].role !== 'user') return;
    const content = list[idx].content;
    this._messages.update((msgs) => msgs.slice(0, idx));   // drop this turn + anything after it
    await this.sendMessage(content);
  }

  /** Re-sends the last user message after an error (drops the failed assistant placeholder). */
  async retryLast(): Promise<void> {
    const list = this._messages();
    const lastUser = [...list].reverse().find((m) => m.role === 'user');
    if (!lastUser) return;
    // Remove any trailing errored/empty assistant turns for this user message.
    this._messages.update((msgs) => {
      const idx = msgs.findIndex((m) => m.id === lastUser.id);
      return idx >= 0 ? msgs.slice(0, idx) : msgs;
    });
    await this.sendMessage(lastUser.content);
  }

  /** Clears all in-memory chat state (on logout / client switch). */
  reset(): void {
    this._conversations.set([]);
    this._messages.set([]);
    this._activeId.set(null);
  }

  // ---- helpers ------------------------------------------------------------------------------

  private async ensureConversation(firstMessage: string): Promise<string> {
    try {
      const convo = await this.call<Conversation>(CTX_CREATE, { Title: this.titleFrom(firstMessage) }, 'Conversation')
        .catch(async (err) => { if (this.devFallback) return this.mockCreate(firstMessage); throw err; });
      const id = convo?.id ?? this.localId('c');
      const entry: Conversation = convo ?? {
        id, title: this.titleFrom(firstMessage), createdAt: new Date().toISOString(), updatedAt: new Date().toISOString(),
      };
      this._conversations.update((list) => this.sortConversations([entry, ...list.filter((c) => c.id !== id)]));
      this._activeId.set(id);
      return id;
    } catch {
      const id = this.localId('c');
      this._activeId.set(id);
      return id;
    }
  }

  private touchConversation(id: string, lastMessage: string): void {
    const now = new Date().toISOString();
    this._conversations.update((list) => this.sortConversations(list.map((c) =>
      c.id === id ? { ...c, updatedAt: now, lastMessage } : c)));
    if (this.devFallback) void this.mockPersist();
  }

  private sortConversations(list: Conversation[]): Conversation[] {
    return [...list].sort((a, b) => (b.updatedAt || '').localeCompare(a.updatedAt || ''));
  }

  private titleFrom(text: string): string {
    const t = text.trim().replace(/\s+/g, ' ');
    return t.length > 48 ? t.slice(0, 45) + '…' : t || 'New chat';
  }

  private localId(prefix: string): string {
    return `${prefix}_${Date.now().toString(36)}_${Math.random().toString(36).slice(2, 8)}`;
  }

  /** One dispatcher round-trip. Resolves the named DataOutPackets value (JSON-parsed). */
  private call<T>(context: string, packets: Record<string, unknown>, outKey?: string): Promise<T | null> {
    return new Promise<T | null>((resolve, reject) => {
      try {
        this.api.getPostApiResponse(
          AI_COMPONENT_ID, context, packets, false,
          (response: any) => {
            try {
              if (response?.Result != null && Number(response.Result) < 0) {
                reject(new Error(response.ErrorMsg || 'The assistant service returned an error.'));
                return;
              }
              if (!outKey) { resolve(null); return; }
              const raw = response?.DataOutPackets?.[outKey];
              if (raw == null) { resolve(null); return; }
              resolve(typeof raw === 'string' ? JSON.parse(raw) : raw);
            } catch (e: any) { reject(new Error(e?.message || 'Could not read the assistant reply.')); }
          },
          { onError: (err: any) => reject(err) },
        );
      } catch (err) { reject(err); }
    });
  }

  // ---- dev fallback (non-production only) ----------------------------------------------------

  private mockStoreKey(): string {
    const client = (this.clientConfig.clientCode() || 'none').toLowerCase();
    const session: any = this.storage.getSessionData();
    const user = (session?.LoginUser?.Code || session?.LoginUser?.Text || 'anon').toString().toLowerCase();
    return `${MOCK_KEY_PREFIX}${client}.${user}`;
  }

  private mockState: { conversations: Conversation[]; messages: Record<string, ChatMessage[]> } | null = null;

  private async mockLoad(): Promise<void> {
    if (this.mockState) return;
    try {
      const { value } = await Preferences.get({ key: this.mockStoreKey() });
      this.mockState = value ? JSON.parse(value) : { conversations: [], messages: {} };
    } catch { this.mockState = { conversations: [], messages: {} }; }
  }

  private async mockPersist(): Promise<void> {
    if (!this.mockState) return;
    // Mirror the in-memory conversation ordering into the store.
    const byId = new Map(this.mockState.conversations.map((c) => [c.id, c]));
    for (const c of this._conversations()) byId.set(c.id, { ...byId.get(c.id), ...c });
    this.mockState.conversations = [...byId.values()];
    const active = this._activeId();
    if (active) this.mockState.messages[active] = this._messages().filter((m) => m.status !== 'error');
    try { await Preferences.set({ key: this.mockStoreKey(), value: JSON.stringify(this.mockState) }); } catch { /* ignore */ }
  }

  private async mockList(): Promise<Conversation[]> {
    await this.mockLoad();
    return this.mockState!.conversations;
  }

  private async mockMessages(id: string): Promise<ChatMessage[]> {
    await this.mockLoad();
    return this.mockState!.messages[id] ?? [];
  }

  private async mockCreate(firstMessage: string): Promise<Conversation> {
    await this.mockLoad();
    const now = new Date().toISOString();
    const convo: Conversation = { id: this.localId('c'), title: this.titleFrom(firstMessage), createdAt: now, updatedAt: now };
    this.mockState!.conversations.unshift(convo);
    this.mockState!.messages[convo.id] = [];
    await this.mockPersist();
    return convo;
  }

  private async mockReply(conversationId: string, userText: string): Promise<ChatMessage> {
    await this.mockLoad();
    // A small, honest canned reply so the UI can be exercised without a live model.
    const name = this.aiConfig.assistantName();
    const body = [
      `**${name}** here (offline preview).`,
      '',
      'The AI backend (`LGT_AI` / `sendMessage`) is not wired yet, so this is a local placeholder. Once it is live you will get real answers about LRs, consignments, pending operations and the current screen.',
    ].join('\n');
    const reply: ChatMessage = {
      id: this.localId('a'), conversationId, role: 'assistant', content: body,
      createdAt: new Date().toISOString(), status: 'done',
      // Offline-only sample so the result card (table / chart / export) is previewable for
      // data-style questions. The live backend supplies real rows via `data` on the reply.
      data: /pending|consign|outstand|custom|booking|deliver|report|how many|revenue|collect/i.test(userText) ? {
        title: 'Customer outstanding (sample)',
        columns: ['Customer', 'Open_LRs', 'Billed', 'Outstanding'],
        rowCount: 5,
        rows: [
          { Customer: 'MERITOR HVS LIMITED', Open_LRs: 180, Billed: 905923, Outstanding: 341200 },
          { Customer: 'DARCL LOGISTICS PVT', Open_LRs: 42, Billed: 345012, Outstanding: 180012 },
          { Customer: 'AGARWAL PACKERS AND MOVERS', Open_LRs: 31, Billed: 411356, Outstanding: 148356 },
          { Customer: 'SHRI SAIKRUPA TRANSPORT', Open_LRs: 23, Billed: 378392, Outstanding: 121092 },
          { Customer: 'MAGNAPLAST TECHNOLOGIES', Open_LRs: 17, Billed: 251208, Outstanding: 85677 },
        ],
      } : undefined,
    };
    const list = this.mockState!.messages[conversationId] ?? [];
    this.mockState!.messages[conversationId] = list;
    await this.mockPersist();
    return reply;
  }

  private async mockDelete(id: string): Promise<null> {
    await this.mockLoad();
    this.mockState!.conversations = this.mockState!.conversations.filter((c) => c.id !== id);
    delete this.mockState!.messages[id];
    try { await Preferences.set({ key: this.mockStoreKey(), value: JSON.stringify(this.mockState) }); } catch { /* ignore */ }
    return null;
  }
}
