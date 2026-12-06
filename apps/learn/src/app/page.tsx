'use client';

import { Container, Section, Stack, Card, Button, Seal, Tagline, Badge } from '@innovasci/ui';

export default function LearnPage() {
  return (
    <>
      <Section variant="default" size="lg">
        <Container size="lg">
          <Stack
            gap={8}
            align="center"
            style={{ textAlign: 'center', maxWidth: '600px', margin: '0 auto' }}
          >
            <Seal size="xl" variant="colour" />
            <Tagline size="lg" variant="colour" />
            <h1
              style={{
                fontFamily: 'var(--font-display)',
                fontSize: '2.25rem',
                fontWeight: 700,
                color: 'var(--colour-text)',
                margin: 0,
              }}
            >
              Student Portal
            </h1>
            <p style={{ fontSize: '1.125rem', color: 'rgba(16, 42, 114, 0.7)', margin: 0 }}>
              Sign in to access your courses, live sessions, projects, and results.
            </p>
          </Stack>
        </Container>
      </Section>

      <Section variant="alt" size="lg">
        <Container size="lg">
          <Card variant="elevated" padding="lg">
            <Stack gap={6}>
              <Stack gap={2} align="center" style={{ textAlign: 'center' }}>
                <h2
                  style={{
                    fontFamily: 'var(--font-display)',
                    fontSize: '1.5rem',
                    fontWeight: 700,
                    margin: 0,
                  }}
                >
                  Sign In
                </h2>
                <p style={{ color: 'rgba(16, 42, 114, 0.75)', margin: 0 }}>
                  Enter your credentials to access the portal
                </p>
              </Stack>
              <Stack gap={4} style={{ maxWidth: '400px', margin: '0 auto' }}>
                <div style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
                  <input
                    type="email"
                    placeholder="Email address"
                    style={{
                      padding: '0.75rem 1rem',
                      borderRadius: '0.75rem',
                      border: '1px solid rgba(16, 42, 114, 0.2)',
                      fontSize: '1rem',
                      width: '100%',
                      boxSizing: 'border-box',
                    }}
                  />
                  <input
                    type="password"
                    placeholder="Password"
                    style={{
                      padding: '0.75rem 1rem',
                      borderRadius: '0.75rem',
                      border: '1px solid rgba(16, 42, 114, 0.2)',
                      fontSize: '1rem',
                      width: '100%',
                      boxSizing: 'border-box',
                    }}
                  />
                  <Button fullWidth size="lg" variant="primary">
                    Sign In
                  </Button>
                </div>
              </Stack>
              <p
                style={{
                  textAlign: 'center',
                  fontSize: '0.875rem',
                  color: 'rgba(16, 42, 114, 0.75)',
                }}
              >
                <a href="/forgot-password" style={{ color: 'var(--colour-primary)' }}>
                  Forgot password?
                </a>
                {' | '}
                <a href="/mfa" style={{ color: 'var(--colour-primary)' }}>
                  MFA help
                </a>
              </p>
            </Stack>
          </Card>
        </Container>
      </Section>

      <Section variant="default" size="lg">
        <Container size="xl">
          <Stack gap={6}>
            <h2
              style={{
                fontFamily: 'var(--font-display)',
                fontSize: '1.5rem',
                fontWeight: 700,
                margin: 0,
              }}
            >
              Student Portal Features
            </h2>
            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
                gap: '1.5rem',
              }}
            >
              {[
                {
                  title: 'Dashboard',
                  desc: 'Progress tracking with "on track / behind" status',
                  badge: 'Core',
                },
                {
                  title: 'Courses & Lessons',
                  desc: 'Video player with captions, speed control, offline download',
                  badge: 'Core',
                },
                {
                  title: 'Live Sessions',
                  desc: 'Calendar, join links, recordings, chat',
                  badge: 'Core',
                },
                {
                  title: 'Tests & Exams',
                  desc: 'Proctored CBT with accommodations support',
                  badge: 'Core',
                },
                {
                  title: 'Projects',
                  desc: 'Brief, proposal, checkpoint, submission workflow',
                  badge: 'Core',
                },
                {
                  title: 'Results',
                  desc: 'Provisional status, result window, remarks',
                  badge: 'Core',
                },
                {
                  title: 'Fees & Payments',
                  desc: 'Invoices, receipts, payment history, scholarships',
                  badge: 'Core',
                },
                {
                  title: 'Documents',
                  desc: 'Certificates, transcripts, proof of enrolment',
                  badge: 'Core',
                },
                { title: 'Security', desc: 'Active devices, MFA, step-up for exams', badge: 'CF4' },
                {
                  title: 'Alumni View',
                  desc: 'Certificate re-download, directory, referrals',
                  badge: 'CF18',
                },
              ].map(item => (
                <Card key={item.title} variant="outlined" padding="lg">
                  <div
                    style={{
                      display: 'flex',
                      alignItems: 'flex-start',
                      justifyContent: 'space-between',
                      marginBottom: '0.75rem',
                    }}
                  >
                    <h3 style={{ fontWeight: 600, margin: 0 }}>{item.title}</h3>
                    <Badge variant="default" size="sm">
                      {item.badge}
                    </Badge>
                  </div>
                  <p style={{ color: 'rgba(16, 42, 114, 0.75)', margin: 0, fontSize: '0.875rem' }}>
                    {item.desc}
                  </p>
                </Card>
              ))}
            </div>
          </Stack>
        </Container>
      </Section>
    </>
  );
}
