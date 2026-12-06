'use client';

import { Container, Section, Stack, Card, Button, Seal, Tagline, Badge } from '@innovasci/ui';

export default function StaffPage() {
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
              Staff Portal
            </h1>
            <p style={{ fontSize: '1.125rem', color: 'rgba(16, 42, 114, 0.7)', margin: 0 }}>
              Role-based access for academic and administrative staff.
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
                  Staff Sign In
                </h2>
                <p style={{ color: 'rgba(16, 42, 114, 0.75)', margin: 0 }}>
                  MFA required for all staff accounts
                </p>
              </Stack>
              <Stack gap={4} style={{ maxWidth: '400px', margin: '0 auto' }}>
                <div style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
                  <input
                    type="email"
                    placeholder="Staff email"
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
                    Sign In with MFA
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
                WebAuthn required for SuperAdmin, SystemAdmin, Finance Officer, Registrar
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
              Staff Roles & Pages
            </h2>
            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))',
                gap: '1.5rem',
              }}
            >
              {[
                {
                  role: 'Academic Director',
                  pages: 'Programme approvals, panels, scholarships, delegations, run list',
                  badge: 'Tier A',
                },
                {
                  role: 'Programme Lead',
                  pages: 'Curriculum, instructors, mentors, moderation, staffing',
                  badge: 'Tier A',
                },
                {
                  role: 'Instructor',
                  pages: 'Content upload, live sessions, project marking, pay',
                  badge: 'Tier C',
                },
                {
                  role: 'Mentor/TA',
                  pages: 'Forum questions, office hours, checkpoint feedback',
                  badge: 'Tier C',
                },
                {
                  role: 'Associate Moderator',
                  pages: 'Moderation samples, second-marker queue',
                  badge: 'Tier C',
                },
                {
                  role: 'Admission Officer',
                  pages: 'Applications queue, decisions, consolidation, leads',
                  badge: 'Tier A',
                },
                {
                  role: 'Examination Officer',
                  pages: 'Question banks, proctoring, exam instances, results',
                  badge: 'Tier A',
                },
                {
                  role: 'Registrar',
                  pages: 'Cohorts, runs, sections, certificates, consolidation',
                  badge: 'Tier A',
                },
                {
                  role: 'Finance Officer',
                  pages: 'Fees, payments, invoices, contracts, payouts',
                  badge: 'Tier A',
                },
                {
                  role: 'Curriculum Quality Lead',
                  pages: 'Quality review queue, content-hours validator',
                  badge: 'Tier A',
                },
                {
                  role: 'Career Services Officer',
                  pages: 'Portfolio reviews, employer directory, partners',
                  badge: 'Tier B',
                },
                {
                  role: 'Alumni Comms Officer',
                  pages: 'Alumni directory, newsletters, public content',
                  badge: 'Tier B',
                },
                {
                  role: 'Support',
                  pages: 'Helpdesk tickets, at-risk follow-up, conduct reports',
                  badge: 'Tier A',
                },
                {
                  role: 'Super Admin',
                  pages: 'Staff accounts, roles, asset vault, audit log',
                  badge: 'Platform',
                },
                {
                  role: 'System Admin',
                  pages: 'Deployments, backups, secrets, monitoring',
                  badge: 'Platform',
                },
                {
                  role: 'Data Protection Officer',
                  pages: 'Processing register, rights requests, audit log (read-only)',
                  badge: 'External',
                },
              ].map(item => (
                <Card key={item.role} variant="outlined" padding="lg">
                  <div
                    style={{
                      display: 'flex',
                      alignItems: 'flex-start',
                      justifyContent: 'space-between',
                      marginBottom: '0.5rem',
                    }}
                  >
                    <h3 style={{ fontWeight: 600, margin: 0 }}>{item.role}</h3>
                    <Badge variant="default" size="sm">
                      {item.badge}
                    </Badge>
                  </div>
                  <p style={{ color: 'rgba(16, 42, 114, 0.75)', margin: 0, fontSize: '0.875rem' }}>
                    {item.pages}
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
