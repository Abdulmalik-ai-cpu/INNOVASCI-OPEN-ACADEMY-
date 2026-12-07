import '@testing-library/jest-dom';
import React from 'react';
import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { NoticeStrip } from './NoticeStrip';
import { NoticeItem } from './noticeUtils';

const disruption: NoticeItem = {
  id: '11111111-1111-1111-1111-111111111111',
  revision: 1,
  kind: 'disruption',
  phase: 'in_progress',
  label: 'Service disruption',
  strip_text: 'Live sessions are not loading.',
  detail_text: 'We are working on it. Next update by 14:30.',
  starts_at: '2027-01-06T12:00:00Z',
  ends_at: null,
  next_update_at: '2027-01-06T14:30:00Z',
  portals: ['signin'],
  dismissible: false,
};

const upcoming: NoticeItem = {
  ...disruption,
  id: '22222222-2222-2222-2222-222222222222',
  kind: 'service_change',
  phase: 'in_progress',
  label: 'Update',
  strip_text: 'New: receipts download from Fees.',
  detail_text: 'Open the Fees page.',
  starts_at: '2027-01-06T20:00:00Z',
  ends_at: null,
  next_update_at: null,
  portals: ['learn'],
  dismissible: true,
};

describe('NoticeStrip', () => {
  beforeEach(() => {
    window.sessionStorage.clear();
    window.localStorage.clear();
  });

  it('shows a cached disruption on the sign-in page without a modal', () => {
    render(<NoticeStrip portal="signin" initialNotices={[disruption]} />);
    expect(screen.getByRole('region', { name: 'Service notices' })).toBeInTheDocument();
    expect(screen.getByText('Live sessions are not loading.')).toBeInTheDocument();
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
    expect(screen.queryByRole('alert')).not.toBeInTheDocument();
  });

  it('shows the fixed local message when neither feed nor API answers', async () => {
    render(<NoticeStrip portal="www" />);
    await waitFor(() =>
      expect(
        screen.getByText(
          "We cannot reach the Academy's servers. Check your connection, then try again."
        )
      ).toBeInTheDocument()
    );
  });

  it('opens details inline, not in a modal', () => {
    render(<NoticeStrip portal="signin" initialNotices={[disruption]} />);
    fireEvent.click(screen.getByRole('button', { name: 'Details' }));
    expect(screen.getByText('We are working on it. Next update by 14:30.')).toBeInTheDocument();
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('brings a dismissed notice back when the revision advances', () => {
    const first = render(<NoticeStrip portal="learn" initialNotices={[upcoming]} />);
    fireEvent.click(screen.getByRole('button', { name: 'Dismiss this notice' }));
    expect(screen.queryByText('New: receipts download from Fees.')).not.toBeInTheDocument();
    first.unmount();
    render(
      <NoticeStrip
        portal="learn"
        initialNotices={[{ ...upcoming, revision: 2, phase: 'in_progress' }]}
      />
    );
    expect(screen.getByText('New: receipts download from Fees.')).toBeInTheDocument();
  });

  it('dismisses an info notice and calls the server handler', () => {
    const onDismiss = jest.fn();
    render(<NoticeStrip portal="learn" initialNotices={[upcoming]} onDismiss={onDismiss} />);
    fireEvent.click(screen.getByRole('button', { name: 'Dismiss this notice' }));
    expect(onDismiss).toHaveBeenCalledWith(upcoming);
    expect(screen.queryByText('New: receipts download from Fees.')).not.toBeInTheDocument();
  });
});
