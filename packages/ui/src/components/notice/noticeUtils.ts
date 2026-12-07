/**
 * Pure helpers for the in-app notice banner (Addendum 1).
 * The browser derives the phase from the times as well as the server does, so
 * a stalled scheduler cannot freeze the strip (NF6.3). Keep this in step with
 * notice.phase() in supabase/migrations/0012_notice_banner.sql.
 */

export type NoticeKind = 'planned_maintenance' | 'disruption' | 'service_change';

export type NoticePhase =
  | 'draft'
  | 'pending_approval'
  | 'upcoming'
  | 'in_progress'
  | 'finished'
  | 'open'
  | 'update'
  | 'resolved'
  | 'expired'
  | 'cancelled';

export interface NoticeItem {
  id: string;
  revision: number;
  kind: NoticeKind;
  phase: NoticePhase;
  label: string;
  strip_text: string;
  detail_text?: string;
  starts_at: string;
  ends_at?: string | null;
  next_update_at?: string | null;
  components?: string[];
  portals?: string[];
  dismissible?: boolean;
  external?: boolean;
  external_service_note?: string | null;
  resolved_text?: string | null;
  resit_url?: string | null;
}

export interface NoticeFeed {
  version: number;
  generated_at: string;
  ttl_seconds: number;
  checksum: string;
  notices: NoticeItem[];
}

export type NoticePortal = 'www' | 'apply' | 'learn' | 'staff' | 'verify' | 'signin';

export const DEFAULT_OFFLINE_MESSAGE =
  "We cannot reach the Academy's servers. Check your connection, then try again.";

export function derivePhase(notice: NoticeItem, now: Date = new Date()): NoticePhase {
  const status = notice.phase;
  if (
    status === 'draft' ||
    status === 'pending_approval' ||
    status === 'expired' ||
    status === 'cancelled'
  ) {
    return status;
  }
  if (status === 'resolved') return 'resolved';
  const starts = new Date(notice.starts_at).getTime();
  const ends = notice.ends_at ? new Date(notice.ends_at).getTime() : null;
  const at = now.getTime();
  if (notice.kind === 'disruption') {
    if (ends !== null && at >= ends) return 'resolved';
    if (notice.next_update_at && at >= new Date(notice.next_update_at).getTime()) return 'update';
    return 'open';
  }
  if (at < starts) return 'upcoming';
  if (ends !== null && at >= ends) return 'finished';
  return 'in_progress';
}

export function isDismissiblePhase(phase: NoticePhase): boolean {
  return phase === 'upcoming' || phase === 'finished' || phase === 'resolved';
}

export function isLive(notice: NoticeItem, now: Date = new Date()): boolean {
  const phase = derivePhase(notice, now);
  return phase !== 'expired' && phase !== 'cancelled';
}

export function matchesPortal(notice: NoticeItem, portal: NoticePortal): boolean {
  return !notice.portals || notice.portals.length === 0 || notice.portals.includes(portal);
}

export function matchesComponent(notice: NoticeItem, component?: string | null): boolean {
  if (!component) return true;
  if (!notice.components || notice.components.length === 0) return true;
  return notice.components.includes(component);
}

export function orderNotices(notices: NoticeItem[], now: Date = new Date()): NoticeItem[] {
  const rank = (n: NoticeItem): number => {
    const phase = derivePhase(n, now);
    if (n.kind === 'disruption' && (phase === 'open' || phase === 'update')) return 0;
    if (phase === 'in_progress') return 1;
    if (phase === 'update') return 2;
    if (phase === 'upcoming') return 3;
    if (phase === 'finished' || phase === 'resolved') return 4;
    return 5;
  };
  return [...notices].sort((a, b) => {
    const byRank = rank(a) - rank(b);
    if (byRank !== 0) return byRank;
    return new Date(a.starts_at).getTime() - new Date(b.starts_at).getTime();
  });
}

/** ISO seconds, matching to_char(... 'YYYY-MM-DD"T"HH24:MI:SS"Z"') in SQL. */
export function isoSeconds(value: string | null | undefined): string {
  if (!value) return '';
  return new Date(value).toISOString().replace(/\.\d{3}Z$/, 'Z');
}

/** Must match notice.fingerprint() exactly (NF6.7). */
export function noticeFingerprint(
  notice: NoticeItem,
  phase: NoticePhase = derivePhase(notice)
): string {
  return [
    notice.id,
    String(notice.revision),
    notice.kind,
    phase,
    notice.strip_text ?? '',
    notice.detail_text ?? '',
    isoSeconds(notice.starts_at),
    isoSeconds(notice.ends_at),
  ].join('|');
}

export function checksumInput(notices: NoticeItem[]): string {
  return [...notices]
    .sort((a, b) => (a.id < b.id ? -1 : a.id > b.id ? 1 : 0))
    .map(n => noticeFingerprint(n))
    .join('\n');
}

export async function sha256Hex(text: string): Promise<string> {
  if (typeof crypto === 'undefined' || !crypto.subtle) {
    throw new Error('Web Crypto is unavailable');
  }
  const bytes = new TextEncoder().encode(text);
  const digest = await crypto.subtle.digest('SHA-256', bytes);
  return Array.from(new Uint8Array(digest))
    .map(b => b.toString(16).padStart(2, '0'))
    .join('');
}

export function normaliseFeed(raw: unknown): NoticeFeed | null {
  if (Array.isArray(raw)) return raw.length > 0 ? normaliseFeed(raw[0]) : null;
  if (!raw || typeof raw !== 'object') return null;
  const record = raw as Record<string, unknown>;
  if ('feed' in record) return normaliseFeed(record.feed);
  const feed = raw as NoticeFeed;
  return Array.isArray(feed.notices) && typeof feed.checksum === 'string' ? feed : null;
}

export async function verifyFeed(feed: NoticeFeed): Promise<boolean> {
  if (!feed || !Array.isArray(feed.notices) || typeof feed.checksum !== 'string') return false;
  const computed = await sha256Hex(checksumInput(feed.notices));
  return computed === feed.checksum.toLowerCase();
}

export interface LocalTime {
  text: string;
  zone: string;
  wat: string;
}

export function formatLocal(iso: string, locale?: string, timeZone?: string): LocalTime {
  const date = new Date(iso);
  const zone = timeZone ?? Intl.DateTimeFormat().resolvedOptions().timeZone;
  const text = new Intl.DateTimeFormat(locale, {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
    timeZone: zone,
    timeZoneName: 'short',
  }).format(date);
  const watClock = new Intl.DateTimeFormat('en-GB', {
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
    timeZone: 'Africa/Lagos',
  }).format(date);
  return { text, zone, wat: `${watClock} WAT` };
}

export function formatUtc(iso: string): string {
  return `${new Date(iso).toISOString().replace(/\.\d{3}Z$/, 'Z')}`;
}

export function noticeKey(notice: NoticeItem): string {
  return `${notice.id}:${notice.revision}`;
}

export function mergeNotices(feed: NoticeItem[], mine: NoticeItem[]): NoticeItem[] {
  const byId = new Map<string, NoticeItem>();
  for (const notice of [...feed, ...mine]) {
    const existing = byId.get(notice.id);
    if (!existing || notice.revision >= existing.revision) byId.set(notice.id, notice);
  }
  return [...byId.values()];
}
