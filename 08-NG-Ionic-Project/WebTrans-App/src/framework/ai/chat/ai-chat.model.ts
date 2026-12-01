/** Chat domain shapes shared by the chat service and the chat UI. */

export type ChatRole = 'user' | 'assistant';
export type ChatMessageStatus = 'sending' | 'streaming' | 'done' | 'error';

/** Structured, tabular result a tool returned — rendered as a table/chart/export card. */
export interface AiResultData {
  title?: string;
  columns: string[];
  rows: Record<string, any>[];
  /** Total rows the tool matched (rows[] may be capped for payload size). */
  rowCount?: number;
  truncated?: boolean;
}

export interface ChatMessage {
  id: string;
  conversationId: string;
  role: ChatRole;
  content: string;
  createdAt: string;
  status?: ChatMessageStatus;
  /** Present when status === 'error'. */
  error?: string;
  /** Present when the answer is backed by tabular data (table/chart/export). */
  data?: AiResultData;
}

export interface Conversation {
  id: string;
  title: string;
  createdAt: string;
  updatedAt: string;
  /** Optional preview of the last message for the history list. */
  lastMessage?: string;
}

export interface SuggestedPrompt {
  label: string;
  prompt: string;
}

/** Default welcome-screen prompts. Overridable per client via the chatAssistant config. */
export const DEFAULT_SUGGESTED_PROMPTS: readonly SuggestedPrompt[] = [
  { label: 'Create an LR', prompt: 'Help me understand how to create an LR.' },
  { label: 'Process a consignment', prompt: 'Show me how to process a consignment.' },
  { label: 'Explain this screen', prompt: 'Help me understand the current screen.' },
  { label: 'Pending operations', prompt: 'Explain the pending operations.' },
];
