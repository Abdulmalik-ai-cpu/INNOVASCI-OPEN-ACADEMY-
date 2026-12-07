import { webcrypto } from 'node:crypto';
import { TextEncoder } from 'node:util';
import {
  NoticeItem,
  checksumInput,
  derivePhase,
  formatLocal,
  normaliseFeed,
  isDismissiblePhase,
  mergeNotices,
  noticeFingerprint,
  orderNotices,
  sha256Hex,
  verifyFeed,
} from './noticeUtils';

const base: NoticeItem = {
  id: '11111111-1111-1111-1111-111111111111',
  revision: 1,
  kind: 'planned_maintenance',
  phase: 'in_progress',
  label: 'Planned maintenance',
  strip_text: 'Planned maintenance tonight.',
  detail_text: 'Save your work.',
  starts_at: '2027-01-06T22:00:00Z',
  ends_at: '2027-01-06T23:00:00Z',
  portals: ['learn'],
  components: ['payments'],
  dismissible: true,
};

const at = (iso: string) => new Date(iso);

beforeAll(() => {
  Object.defineProperty(globalThis, 'crypto', { value: webcrypto, configurable: true });
  Object.defineProperty(globalThis, 'TextEncoder', { value: TextEncoder, configurable: true });
});

describe('notice phase', () => {
  it('derives upcoming, in progress and finished from the times', () => {
    expect(derivePhase(base, at('2027-01-06T21:00:00Z'))).toBe('upcoming');
    expect(derivePhase(base, at('2027-01-06T22:30:00Z'))).toBe('in_progress');
    expect(derivePhase(base, at('2027-01-07T00:00:00Z'))).toBe('finished');
  });

  it('derives open and update for a disruption', () => {
    const disruption: NoticeItem = {
      ...base,
      kind: 'disruption',
      ends_at: null,
      next_update_at: '2027-01-06T22:30:00Z',
    };
    expect(derivePhase(disruption, at('2027-01-06T22:10:00Z'))).toBe('open');
    expect(derivePhase(disruption, at('2027-01-06T22:40:00Z'))).toBe('update');
  });

  it('lets in-progress maintenance be seen but not dismissed', () => {
    expect(isDismissiblePhase('in_progress')).toBe(false);
    expect(isDismissiblePhase('upcoming')).toBe(true);
  });
});

describe('ordering and merging', () => {
  it('puts an open disruption first', () => {
    const disruption: NoticeItem = {
      ...base,
      id: '22222222-2222-2222-2222-222222222222',
      kind: 'disruption',
    };
    const ordered = orderNotices([base, disruption], at('2027-01-06T22:10:00Z'));
    expect(ordered[0].kind).toBe('disruption');
  });

  it('keeps the higher revision for the same notice', () => {
    const newer = { ...base, revision: 2, strip_text: 'Newer text' };
    expect(mergeNotices([base], [newer])[0].revision).toBe(2);
  });
});

describe('fingerprint and checksum', () => {
  it('matches the SQL fingerprint shape', () => {
    expect(noticeFingerprint(base, 'upcoming')).toBe(
      '11111111-1111-1111-1111-111111111111|1|planned_maintenance|upcoming|Planned maintenance tonight.|Save your work.|2027-01-06T22:00:00Z|2027-01-06T23:00:00Z'
    );
  });

  it('unwraps a PostgREST row or array before verifying', () => {
    const feed = { version: 1, checksum: 'abc', notices: [] };
    expect(normaliseFeed(feed)).toEqual(feed);
    expect(normaliseFeed([{ feed }])).toEqual(feed);
    expect(normaliseFeed({ feed })).toEqual(feed);
    expect(normaliseFeed([{ feed: { notices: [] } }])).toBeNull();
  });

  it('verifies a feed checksum and rejects a tampered one', async () => {
    const checksum = await sha256Hex(checksumInput([base]));
    const feed = {
      version: 1,
      generated_at: '2027-01-06T20:00:00Z',
      ttl_seconds: 60,
      checksum,
      notices: [base],
    };
    await expect(verifyFeed(feed)).resolves.toBe(true);
    await expect(
      verifyFeed({ ...feed, notices: [{ ...base, strip_text: 'tampered' }] })
    ).resolves.toBe(false);
  });
});

describe('local time', () => {
  it('shows the viewer zone and WAT', () => {
    const local = formatLocal('2027-01-06T22:00:00Z', 'en-GB', 'Europe/London');
    expect(local.text).toMatch(/22:00/);
    expect(local.wat).toMatch(/23:00/);
    expect(local.wat).toMatch(/WAT/);
  });
});
