/**
 * InnovaSci Open Academy Auth Types
 * Shared types for authentication and authorization
 */

import type { User as SupabaseUser, Session as SupabaseSession } from '@supabase/supabase-js';

// ============================================================
// ROLE TYPES (from core.role_type enum)
// ============================================================

export type RoleType =
  | 'AcademicDirector'
  | 'ProgrammeLead'
  | 'Instructor'
  | 'MentorTA'
  | 'AssociateModerator'
  | 'AdmissionOfficer'
  | 'ExaminationOfficer'
  | 'Registrar'
  | 'FinanceOfficer'
  | 'CurriculumQualityLead'
  | 'CareerServicesOfficer'
  | 'AlumniCommsOfficer'
  | 'Support'
  | 'SuperAdmin'
  | 'SystemAdmin'
  | 'DataProtectionOfficer';

export type OrgUnitType =
  | 'Academy'
  | 'Domain'
  | 'ProgrammeFamily'
  | 'Programme'
  | 'Course'
  | 'Cohort'
  | 'Section';

export type AssignmentStatus = 'active' | 'revoked' | 'expired';

export type ProfileKind = 'student' | 'applicant' | 'staff' | 'partner';

export type ProfileStatus = 'active' | 'suspended' | 'closed';

export type StaffAccountStatus = 'pending' | 'active' | 'suspended' | 'closed';

export type PanelType = 'conduct' | 'appeals' | 'scholarship';

export type PanelStatus = 'pending' | 'active' | 'decided' | 'closed';

export type DelegationStatus = 'active' | 'expired' | 'revoked';

export type FactorResetStatus = 'pending' | 'approved' | 'rejected' | 'completed';

export type SecurityEventType =
  | 'concurrent_login'
  | 'device_change'
  | 'mfa_reset'
  | 'lockout'
  | 'impersonation_flag';

export type StepUpPurpose =
  | 'exam'
  | 'payment_change'
  | 'email_change'
  | 'phone_change'
  | 'profile_change';

// ============================================================
// DATABASE ROW TYPES
// ============================================================

export interface Profile {
  id: string;
  user_id: string;
  legal_name: string;
  display_name: string | null;
  email_verified_at: string | null;
  phone: string | null;
  country_code: string | null;
  time_zone: string;
  locale: string;
  kind: ProfileKind;
  status: ProfileStatus;
  created_at: string;
  updated_at: string;
}

export interface RoleAssignment {
  id: string;
  user_id: string;
  role_type: RoleType;
  org_unit_type: OrgUnitType | null;
  org_unit_id: string | null;
  scope_start_date: string;
  scope_end_date: string | null;
  assigned_by: string;
  status: AssignmentStatus;
  revoked_by: string | null;
  revoked_reason: string | null;
  created_at: string;
  updated_at: string;
}

export interface StaffAccount {
  id: string;
  user_id: string;
  status: StaffAccountStatus;
  mfa_enrolled_at: string | null;
  webauthn_enrolled_at: string | null;
  created_at: string;
  updated_at: string;
}

export interface Panel {
  id: string;
  panel_type: PanelType;
  case_ref: string;
  chair_user_id: string;
  status: PanelStatus;
  created_at: string;
  updated_at: string;
  decided_at: string | null;
  decided_by: string | null;
}

export interface PanelMember {
  id: string;
  panel_id: string;
  user_id: string;
  role_in_panel: string;
  recusal_checked_at: string;
  created_at: string;
}

export interface RecusalFact {
  id: string;
  user_id: string;
  case_ref: string;
  fact_type: string;
  source_table: string;
  source_id: string;
  acting_role: RoleType | null;
  created_at: string;
}

export interface Delegation {
  id: string;
  decision_type: string;
  from_user_id: string;
  to_user_id: string;
  starts_at: string;
  ends_at: string;
  created_by: string;
  status: DelegationStatus;
  created_at: string;
  updated_at: string;
}

export interface FactorResetRequest {
  id: string;
  user_id: string;
  requested_by: string;
  approver_1: string;
  approver_2: string;
  status: FactorResetStatus;
  created_at: string;
  updated_at: string;
  completed_at: string | null;
}

export interface AuditLog {
  id: string;
  occurred_at: string;
  actor_user_id: string;
  acting_role: RoleType | null;
  action: string;
  object_type: string;
  object_id: string | null;
  before: Record<string, unknown> | null;
  after: Record<string, unknown> | null;
  ip: string | null;
  request_id: string | null;
  prev_hash: string;
  row_hash: string;
  created_at: string;
}

export interface Setting {
  id: string;
  key: string;
  value: Record<string, unknown>;
  scope_type: OrgUnitType | null;
  scope_id: string | null;
  effective_from: string;
  set_by: string;
  reason: string | null;
  created_at: string;
}

export interface StudentDevice {
  id: string;
  user_id: string;
  device_label: string;
  first_seen: string;
  last_seen: string;
  last_ip_country: string | null;
  ended_at: string | null;
  created_at: string;
  updated_at: string;
}

export interface SecurityEvent {
  id: string;
  user_id: string;
  event_type: SecurityEventType;
  detail: Record<string, unknown>;
  reviewed_by: string | null;
  outcome: string | null;
  created_at: string;
  reviewed_at: string | null;
}

export interface StepUpChallenge {
  id: string;
  user_id: string;
  purpose: StepUpPurpose;
  code_hash: string;
  expires_at: string;
  consumed_at: string | null;
  created_at: string;
}

export interface StepUpGrant {
  id: string;
  user_id: string;
  purpose: StepUpPurpose;
  granted_at: string;
  expires_at: string;
  consumed_at: string | null;
  created_at: string;
}

export interface Approval {
  id: string;
  action: string;
  requester_id: string;
  approver_1_id: string | null;
  approver_2_id: string | null;
  status: string;
  expires_at: string;
  created_at: string;
  decided_at: string | null;
}

// ============================================================
// JWT CLAIMS
// ============================================================

export interface JWTClaims {
  sub: string;
  aud: string;
  role: string;
  email: string;
  email_confirmed_at: string;
  phone: string;
  app_metadata: {
    provider: string;
    providers: string[];
    is_staff?: boolean;
  };
  user_metadata: {
    legal_name?: string;
    display_name?: string;
    is_staff?: boolean;
  };
  aal: 'aal1' | 'aal2' | 'aal3';
  amr: string[];
  mfa_verified: boolean;
  staff: boolean;
  session_id: string;
  exp: number;
  iat: number;
}

// ============================================================
// AUTH STATE
// ============================================================

export interface AuthState {
  user: SupabaseUser | null;
  session: SupabaseSession | null;
  profile: Profile | null;
  roleAssignments: RoleAssignment[];
  staffAccount: StaffAccount | null;
  loading: boolean;
  error: Error | null;
}

export interface AuthContextValue extends AuthState {
  signIn: (email: string, password: string) => Promise<{ error: Error | null }>;
  signUp: (email: string, password: string, metadata?: Record<string, unknown>) => Promise<{ error: Error | null }>;
  signOut: () => Promise<void>;
  resetPassword: (email: string) => Promise<{ error: Error | null }>;
  updatePassword: (password: string) => Promise<{ error: Error | null }>;
  refreshSession: () => Promise<void>;
  hasRole: (role: RoleType, unitType?: OrgUnitType, unitId?: string) => boolean;
  inScope: (unitType: OrgUnitType, unitId: string) => boolean;
  isPanelMember: (panelId: string) => boolean;
  isRecused: (userId: string, caseRef: string) => boolean;
  currentRoleFor: (action: string) => RoleType | null;
  requireStepUp: (purpose: StepUpPurpose) => boolean;
}

// ============================================================
// API RESPONSE TYPES
// ============================================================

export interface ApiResponse<T = unknown> {
  data: T | null;
  error: ApiError | null;
}

export interface ApiError {
  code: string;
  message: string;
  details?: Record<string, unknown>;
  status: number;
}

// ============================================================
// EDGE FUNCTION TYPES
// ============================================================

export interface CreateStaffRequest {
  email: string;
  legal_name: string;
  display_name?: string;
  role_type: RoleType;
  org_unit_type?: OrgUnitType;
  org_unit_id?: string;
  scope_start_date?: string;
  scope_end_date?: string;
}

export interface RevokeRoleRequest {
  assignment_id: string;
  reason: string;
}

export interface ResetFactorRequest {
  user_id: string;
  approver_1_id: string;
  approver_2_id: string;
}

export interface StepUpIssueRequest {
  purpose: StepUpPurpose;
}

export interface StepUpVerifyRequest {
  challenge_id: string;
  code: string;
}

// ============================================================
// PERMISSION CHECK TYPES
// ============================================================

export interface PermissionCheck {
  allowed: boolean;
  reason?: string;
  requiredRole?: RoleType;
  requiredScope?: { type: OrgUnitType; id: string };
}

// ============================================================
// MFA TYPES
// ============================================================

export type MFAFactorType = 'totp' | 'webauthn' | 'email_stepup';

export interface MFAFactor {
  id: string;
  factor_type: MFAFactorType;
  friendly_name: string;
  created_at: string;
  last_used_at: string | null;
}

export interface MFAEnrollment {
  factor_type: MFAFactorType;
  secret?: string; // For TOTP
  qr_code?: string; // For TOTP
  recovery_codes?: string[]; // For TOTP
  credential_id?: string; // For WebAuthn
}

// ============================================================
// ORG UNIT TYPES (for scope)
// ============================================================

export interface OrgUnit {
  id: string;
  unit_type: OrgUnitType;
  code: string;
  name: string;
  parent_type: OrgUnitType | null;
  parent_id: string | null;
  status: string;
  created_at: string;
  updated_at: string;
}

export interface OrgUnitClosure {
  ancestor_type: OrgUnitType;
  ancestor_id: string;
  descendant_type: OrgUnitType;
  descendant_id: string;
  depth: number;
}

// ============================================================
// UTILITY TYPES
// ============================================================

export type WithRequired<T, K extends keyof T> = T & { [P in K]-?: T[P] };
export type WithOptional<T, K extends keyof T> = Omit<T, K> & Partial<Pick<T, K>>;