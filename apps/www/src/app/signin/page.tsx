import type { Metadata } from 'next';
import { NoticeStrip } from '@innovasci/ui';

export const metadata: Metadata = {
  title: 'Sign in',
  description: 'Sign in to the InnovaSci Open Academy.',
};

export default function SignInPage() {
  return (
    <main id="main-content" className="mx-auto max-w-md px-6 py-16">
      <NoticeStrip portal="signin" component="signin" />
      <h1 className="mt-8 text-2xl font-semibold text-dark-navy">Sign in</h1>
      <p className="mt-3 text-sm text-dark-navy">
        Active maintenance and service notices appear above, so you know why sign-in may be
        unavailable.
      </p>
    </main>
  );
}
