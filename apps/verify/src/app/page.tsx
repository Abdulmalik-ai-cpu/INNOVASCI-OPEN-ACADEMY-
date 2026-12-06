'use client';

import {
  Container,
  Section,
  Stack,
  Card,
  Input,
  Button,
  Seal,
  Tagline,
  Badge,
} from '@innovasci/ui';

export default function VerifyPage() {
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
              Verify a Certificate
            </h1>
            <p style={{ fontSize: '1.125rem', color: 'rgba(16, 42, 114, 0.7)', margin: 0 }}>
              Enter a certificate reference number to verify its authenticity.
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
                  Certificate Verification
                </h2>
                <p style={{ color: 'rgba(16, 42, 114, 0.75)', margin: 0 }}>
                  Every certificate has a unique reference number and QR code for verification
                </p>
              </Stack>
              <Stack gap={4} style={{ maxWidth: '500px', margin: '0 auto' }}>
                <Input
                  label="Certificate Reference Number"
                  placeholder="e.g., CERT-ACA-2027-CLS01-000123"
                  hint="Found on the certificate document"
                />
                <Button fullWidth size="lg" variant="primary">
                  Verify Certificate
                </Button>
              </Stack>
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
              Verification Features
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
                  title: 'Public Verification',
                  desc: 'Anyone can verify a certificate without an account',
                  badge: 'Public',
                },
                {
                  title: 'QR Code Scan',
                  desc: 'Scan the QR code on the certificate for instant verification',
                  badge: 'Mobile',
                },
                {
                  title: 'Certificate Details',
                  desc: 'View programme, cohort, result, grade band, and issue date',
                  badge: 'Detail',
                },
                {
                  title: 'PKI Signature',
                  desc: 'Cryptographic verification with Registrar & Academic Director keys',
                  badge: 'Security',
                },
                {
                  title: 'Transcript Verification',
                  desc: 'Verify level statements and full transcripts',
                  badge: 'Academic',
                },
                {
                  title: 'Status Indicators',
                  desc: 'Issued, Superseded, or Revoked status shown clearly',
                  badge: 'Status',
                },
                {
                  title: 'Employer Portal',
                  desc: 'Employers can verify multiple certificates in bulk',
                  badge: 'CF11',
                },
                {
                  title: 'Alumni Consent',
                  desc: 'Graduates control what employers can see',
                  badge: 'Privacy',
                },
                {
                  title: 'Audit Trail',
                  desc: 'Every verification is logged for compliance',
                  badge: 'Audit',
                },
              ].map(item => (
                <Card key={item.title} variant="outlined" padding="lg">
                  <div
                    style={{
                      display: 'flex',
                      alignItems: 'flex-start',
                      justifyContent: 'space-between',
                      marginBottom: '0.5rem',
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

      <Section variant="dark" size="lg">
        <Container size="lg">
          <Stack gap={4} align="center" style={{ textAlign: 'center' }}>
            <h2
              style={{
                fontFamily: 'var(--font-display)',
                fontSize: '1.5rem',
                fontWeight: 700,
                color: 'white',
                margin: 0,
              }}
            >
              Need to Verify Multiple Certificates?
            </h2>
            <p style={{ color: 'rgba(255,255,255,0.8)', margin: 0 }}>
              Employers and sponsors can register for bulk verification access.
            </p>
            <Button variant="secondary" size="lg">
              Register for Employer Portal
            </Button>
          </Stack>
        </Container>
      </Section>
    </>
  );
}
