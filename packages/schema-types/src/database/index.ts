/**
 * InnovaSci Open Academy Database Types
 * Generated from Supabase schema - matches migrations exactly
 *
 * @package @innovasci/schema-types
 * @version 0.0.0
 */

// ============================================================
// ENUMS
// ============================================================

export type ProfileKind = 'student' | 'applicant' | 'staff' | 'partner';
export type ProfileStatus = 'active' | 'suspended' | 'closed';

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
  'Academy' | 'Domain' | 'ProgrammeFamily' | 'Programme' | 'Course' | 'Cohort' | 'Section';

export type AssignmentStatus = 'active' | 'revoked' | 'expired';
export type PanelType = 'conduct' | 'appeals' | 'scholarship';
export type PanelStatus = 'pending' | 'active' | 'decided' | 'closed';
export type DelegationStatus = 'active' | 'expired' | 'revoked';
export type FactorResetStatus = 'pending' | 'approved' | 'rejected' | 'completed';
export type StaffAccountStatus = 'pending' | 'active' | 'suspended' | 'closed';

export type SecurityEventType =
  'concurrent_login' | 'device_change' | 'mfa_reset' | 'lockout' | 'impersonation_flag';

export type StepUpPurpose =
  'exam' | 'payment_change' | 'email_change' | 'phone_change' | 'profile_change';

export type RecusalFactType =
  'taught' | 'marked' | 'moderated' | 'investigated' | 'recommended' | 'declared_interest';

// ============================================================
// CORE TABLES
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
  fact_type: RecusalFactType;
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
// ORG TABLES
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
// PLATFORM TABLES
// ============================================================

export interface OutboxEvent {
  id: string;
  event_type: string;
  payload: Record<string, unknown>;
  created_at: string;
  processed_at: string | null;
  attempts: number;
  last_error: string | null;
}

// ============================================================
// VIEW TYPES (for API responses)
// ============================================================

export interface ProfileWithRoles extends Profile {
  role_assignments: RoleAssignment[];
  staff_account: StaffAccount | null;
}

export interface RoleAssignmentWithScope extends RoleAssignment {
  org_unit_name?: string;
  org_unit_code?: string;
}

export interface PanelWithMembers extends Panel {
  members: (PanelMember & { profile: Profile })[];
}

export interface DelegationWithUsers extends Delegation {
  from_user: Profile;
  to_user: Profile;
}

export interface SettingWithScope extends Setting {
  scope_name?: string;
  scope_code?: string;
}

// ============================================================
// DATABASE SCHEMA TYPE
// ============================================================

export interface Database {
  public: {
    Tables: {
      // Core tables
      profiles: {
        Row: Profile;
        Insert: Omit<Profile, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<Profile, 'id' | 'created_at' | 'updated_at'>>;
      };
      role_assignments: {
        Row: RoleAssignment;
        Insert: Omit<RoleAssignment, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<RoleAssignment, 'id' | 'created_at' | 'updated_at'>>;
      };
      staff_accounts: {
        Row: StaffAccount;
        Insert: Omit<StaffAccount, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<StaffAccount, 'id' | 'created_at' | 'updated_at'>>;
      };
      panels: {
        Row: Panel;
        Insert: Omit<Panel, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<Panel, 'id' | 'created_at' | 'updated_at'>>;
      };
      panel_members: {
        Row: PanelMember;
        Insert: Omit<PanelMember, 'id' | 'created_at'>;
        Update: Partial<Omit<PanelMember, 'id' | 'created_at'>>;
      };
      recusal_facts: {
        Row: RecusalFact;
        Insert: Omit<RecusalFact, 'id' | 'created_at'>;
        Update: Partial<Omit<RecusalFact, 'id' | 'created_at'>>;
      };
      delegations: {
        Row: Delegation;
        Insert: Omit<Delegation, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<Delegation, 'id' | 'created_at' | 'updated_at'>>;
      };
      factor_reset_requests: {
        Row: FactorResetRequest;
        Insert: Omit<FactorResetRequest, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<FactorResetRequest, 'id' | 'created_at' | 'updated_at'>>;
      };
      audit_log: {
        Row: AuditLog;
        Insert: Omit<AuditLog, 'id' | 'created_at'>;
        Update: never; // Append-only
      };
      student_devices: {
        Row: StudentDevice;
        Insert: Omit<StudentDevice, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<StudentDevice, 'id' | 'created_at' | 'updated_at'>>;
      };
      security_events: {
        Row: SecurityEvent;
        Insert: Omit<SecurityEvent, 'id' | 'created_at'>;
        Update: Partial<Omit<SecurityEvent, 'id' | 'created_at'>>;
      };
      stepup_challenges: {
        Row: StepUpChallenge;
        Insert: Omit<StepUpChallenge, 'id' | 'created_at'>;
        Update: Partial<Omit<StepUpChallenge, 'id' | 'created_at'>>;
      };
      stepup_grants: {
        Row: StepUpGrant;
        Insert: Omit<StepUpGrant, 'id' | 'created_at'>;
        Update: Partial<Omit<StepUpGrant, 'id' | 'created_at'>>;
      };
      approvals: {
        Row: Approval;
        Insert: Omit<Approval, 'id' | 'created_at'>;
        Update: Partial<Omit<Approval, 'id' | 'created_at'>>;
      };
      // Org tables
      org_units: {
        Row: OrgUnit;
        Insert: Omit<OrgUnit, 'id' | 'created_at' | 'updated_at'>;
        Update: Partial<Omit<OrgUnit, 'id' | 'created_at' | 'updated_at'>>;
      };
      org_unit_closure: {
        Row: OrgUnitClosure;
        Insert: OrgUnitClosure;
        Update: never;
      };
      // Platform tables
      settings: {
        Row: Setting;
        Insert: Omit<Setting, 'id' | 'created_at'>;
        Update: Partial<Omit<Setting, 'id' | 'created_at'>>;
      };
      outbox: {
        Row: OutboxEvent;
        Insert: Omit<OutboxEvent, 'id' | 'created_at'>;
        Update: Partial<Omit<OutboxEvent, 'id' | 'created_at'>>;
      };
    };
    Views: {
      // Views will be added as they are created
    };
    Functions: {
      // Core functions
      has_role: {
        Args: { p_role: RoleType; p_unit_type?: OrgUnitType; p_unit_id?: string };
        Returns: boolean;
      };
      in_scope: {
        Args: { p_unit_type: OrgUnitType; p_unit_id: string };
        Returns: boolean;
      };
      is_panel_member: {
        Args: { p_panel: string };
        Returns: boolean;
      };
      is_recused: {
        Args: { p_user_id: string; p_case_ref: string };
        Returns: boolean;
      };
      current_role_for: {
        Args: { p_action: string };
        Returns: RoleType | null;
      };
      require_step_up: {
        Args: { p_purpose: StepUpPurpose };
        Returns: boolean;
      };
      audit: {
        Args: {
          p_action: string;
          p_object_type: string;
          p_object_id?: string;
          p_before?: Record<string, unknown>;
          p_after?: Record<string, unknown>;
          p_ip?: string;
          p_request_id?: string;
        };
        Returns: void;
      };
      // Staff functions
      create_staff_account: {
        Args: {
          p_email: string;
          p_legal_name: string;
          p_display_name: string;
          p_role_type: RoleType;
          p_org_unit_type: OrgUnitType | null;
          p_org_unit_id: string | null;
          p_scope_start_date: string;
          p_scope_end_date: string | null;
        };
        Returns: string;
      };
      revoke_role: {
        Args: { p_assignment_id: string; p_reason: string };
        Returns: void;
      };
      // Panel functions
      create_panel: {
        Args: {
          p_panel_type: PanelType;
          p_case_ref: string;
          p_chair_user_id: string;
          p_member_user_ids: string[];
        };
        Returns: string;
      };
      add_panel_member: {
        Args: { p_panel_id: string; p_user_id: string; p_role_in_panel?: string };
        Returns: void;
      };
      // Delegation functions
      create_delegation: {
        Args: {
          p_decision_type: string;
          p_from_user_id: string;
          p_to_user_id: string;
          p_starts_at: string;
          p_ends_at: string;
        };
        Returns: string;
      };
      check_delegation: {
        Args: { p_decision_type: string; p_user_id: string };
        Returns: boolean;
      };
      // Student security functions
      record_device_login: {
        Args: { p_user_id: string; p_device_label: string; p_ip_country: string };
        Returns: void;
      };
      end_session: {
        Args: { p_user_id: string; p_device_label: string };
        Returns: void;
      };
      revoke_all_sessions_except: {
        Args: { p_user_id: string; p_keep_device_label: string };
        Returns: void;
      };
      issue_stepup_challenge: {
        Args: { p_user_id: string; p_purpose: StepUpPurpose };
        Returns: string;
      };
      verify_stepup_challenge: {
        Args: { p_challenge_id: string; p_code: string };
        Returns: boolean;
      };
      // Settings functions
      settings_get: {
        Args: { p_key: string; p_scope_type?: OrgUnitType; p_scope_id?: string };
        Returns: Record<string, unknown>;
      };
      settings_set: {
        Args: {
          p_key: string;
          p_value: Record<string, unknown>;
          p_scope_type?: OrgUnitType;
          p_scope_id?: string;
          p_reason: string;
        };
        Returns: string;
      };
      // Job functions
      job_expire_assignments: {
        Args: Record<string, never>;
        Returns: void;
      };
      job_expire_delegations: {
        Args: Record<string, never>;
        Returns: void;
      };
      job_verify_audit_chain: {
        Args: Record<string, never>;
        Returns: void;
      };
      // Org functions
      refresh_unit_closure: {
        Args: Record<string, never>;
        Returns: void;
      };
    };
    Enums: {
      profile_kind: ProfileKind;
      profile_status: ProfileStatus;
      role_type: RoleType;
      org_unit_type: OrgUnitType;
      assignment_status: AssignmentStatus;
      panel_type: PanelType;
      panel_status: PanelStatus;
      delegation_status: DelegationStatus;
      factor_reset_status: FactorResetStatus;
      staff_account_status: StaffAccountStatus;
      security_event_type: SecurityEventType;
      stepup_purpose: StepUpPurpose;
    };
  };
}

// ============================================================
// SUPABASE CLIENT TYPES
// ============================================================

import type { SupabaseClient } from '@supabase/supabase-js';

export type TypedSupabaseClient = SupabaseClient<Database>;
