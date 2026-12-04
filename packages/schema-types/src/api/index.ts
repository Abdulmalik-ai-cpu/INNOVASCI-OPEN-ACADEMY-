/**
 * InnovaSci Open Academy API Types
 * Request/Response types for API endpoints
 *
 * @package @innovasci/schema-types
 * @version 0.0.0
 */

import type {
  RoleType,
  OrgUnitType,
  ProfileKind,
  ProfileStatus,
  AssignmentStatus,
  PanelType,
  PanelStatus,
  DelegationStatus,
  FactorResetStatus,
  StaffAccountStatus,
  SecurityEventType,
  StepUpPurpose,
  Profile,
  RoleAssignment,
  StaffAccount,
  Panel,
  PanelMember,
  RecusalFact,
  Delegation,
  FactorResetRequest,
  AuditLog,
  Setting,
  StudentDevice,
  SecurityEvent,
  StepUpChallenge,
  StepUpGrant,
  Approval,
  OrgUnit,
} from '../database';

// ============================================================
// COMMON API TYPES
// ============================================================

export interface ApiResponse<T = unknown> {
  data: T | null;
  error: ApiError | null;
  meta?: ApiMeta;
}

export interface ApiError {
  code: string;
  message: string;
  details?: Record<string, unknown>;
  status: number;
}

export interface ApiMeta {
  pagination?: PaginationMeta;
  timestamp: string;
  requestId: string;
}

export interface PaginationMeta {
  page: number;
  pageSize: number;
  totalPages: number;
  totalItems: number;
  hasNextPage: boolean;
  hasPreviousPage: boolean;
}

export interface PaginationParams {
  page?: number;
  pageSize?: number;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

// ============================================================
// AUTH API TYPES
// ============================================================

export interface SignInRequest {
  email: string;
  password: string;
}

export interface SignUpRequest {
  email: string;
  password: string;
  legalName?: string;
  displayName?: string;
}

export interface ResetPasswordRequest {
  email: string;
}

export interface UpdatePasswordRequest {
  password: string;
}

export interface AuthResponse {
  user: {
    id: string;
    email: string;
    emailConfirmedAt: string | null;
    createdAt: string;
  };
  session: {
    accessToken: string;
    refreshToken: string;
    expiresIn: number;
    tokenType: string;
  } | null;
  profile: Profile | null;
}

export interface MFAEnrollResponse {
  factorId: string;
  secret: string;
  qrCode: string;
  recoveryCodes: string[];
}

export interface MFAVerifyRequest {
  factorId: string;
  code: string;
}

export interface MFAFactor {
  id: string;
  factorType: 'totp' | 'webauthn';
  friendlyName: string;
  createdAt: string;
  lastUsedAt: string | null;
}

// ============================================================
// STAFF API TYPES
// ============================================================

export interface CreateStaffRequest {
  email: string;
  legalName: string;
  displayName?: string;
  roleType: RoleType;
  orgUnitType?: OrgUnitType;
  orgUnitId?: string;
  scopeStartDate?: string;
  scopeEndDate?: string;
}

export interface CreateStaffResponse {
  userId: string;
  message: string;
}

export interface RevokeRoleRequest {
  assignmentId: string;
  reason: string;
}

export interface ResetFactorRequest {
  userId: string;
  approver1Id: string;
  approver2Id: string;
}

export interface ResetFactorResponse {
  requestId: string;
  message: string;
}

export interface StaffListParams extends PaginationParams {
  roleType?: RoleType;
  status?: StaffAccountStatus;
  orgUnitType?: OrgUnitType;
  orgUnitId?: string;
}

export interface StaffListResponse {
  staff: (Profile & { roleAssignments: RoleAssignment[]; staffAccount: StaffAccount | null })[];
  meta: ApiMeta;
}

// ============================================================
// PANEL API TYPES
// ============================================================

export interface CreatePanelRequest {
  panelType: PanelType;
  caseRef: string;
  chairUserId: string;
  memberUserIds: string[];
}

export interface CreatePanelResponse {
  panelId: string;
}

export interface AddPanelMemberRequest {
  panelId: string;
  userId: string;
  roleInPanel?: string;
}

export interface PanelListParams extends PaginationParams {
  panelType?: PanelType;
  status?: PanelStatus;
  caseRef?: string;
}

export interface PanelListResponse {
  panels: (Panel & { members: PanelMember[] })[];
  meta: ApiMeta;
}

// ============================================================
// DELEGATION API TYPES
// ============================================================

export interface CreateDelegationRequest {
  decisionType: string;
  fromUserId: string;
  toUserId: string;
  startsAt: string;
  endsAt: string;
}

export interface CreateDelegationResponse {
  delegationId: string;
}

export interface DelegationListParams extends PaginationParams {
  decisionType?: string;
  fromUserId?: string;
  toUserId?: string;
  status?: DelegationStatus;
}

export interface DelegationListResponse {
  delegations: (Delegation & { fromUser: Profile; toUser: Profile })[];
  meta: ApiMeta;
}

// ============================================================
// SETTINGS API TYPES
// ============================================================

export interface GetSettingRequest {
  key: string;
  scopeType?: OrgUnitType;
  scopeId?: string;
}

export interface GetSettingResponse {
  value: Record<string, unknown>;
}

export interface SetSettingRequest {
  key: string;
  value: Record<string, unknown>;
  scopeType?: OrgUnitType;
  scopeId?: string;
  reason: string;
}

export interface SetSettingResponse {
  id: string;
}

export interface SettingListParams extends PaginationParams {
  key?: string;
  scopeType?: OrgUnitType;
  scopeId?: string;
}

export interface SettingListResponse {
  settings: Setting[];
  meta: ApiMeta;
}

// ============================================================
// STUDENT SECURITY API TYPES
// ============================================================

export interface RecordDeviceLoginRequest {
  userId: string;
  deviceLabel: string;
  ipCountry: string;
}

export interface EndSessionRequest {
  userId: string;
  deviceLabel: string;
}

export interface RevokeSessionsRequest {
  userId: string;
  keepDeviceLabel: string;
}

export interface StepUpIssueRequest {
  purpose: StepUpPurpose;
}

export interface StepUpIssueResponse {
  challengeId: string;
}

export interface StepUpVerifyRequest {
  challengeId: string;
  code: string;
}

export interface StepUpVerifyResponse {
  success: boolean;
  grantDurationMinutes: number;
}

export interface DeviceListResponse {
  devices: StudentDevice[];
}

export interface SecurityEventListParams extends PaginationParams {
  userId?: string;
  eventType?: SecurityEventType;
  outcome?: string;
}

export interface SecurityEventListResponse {
  events: SecurityEvent[];
  meta: ApiMeta;
}

// ============================================================
// ORG UNIT API TYPES
// ============================================================

export interface CreateOrgUnitRequest {
  unitType: OrgUnitType;
  code: string;
  name: string;
  parentType?: OrgUnitType;
  parentId?: string;
}

export interface UpdateOrgUnitRequest {
  code?: string;
  name?: string;
  parentType?: OrgUnitType | null;
  parentId?: string | null;
  status?: string;
}

export interface OrgUnitListParams extends PaginationParams {
  unitType?: OrgUnitType;
  parentType?: OrgUnitType;
  parentId?: string;
  status?: string;
}

export interface OrgUnitListResponse {
  units: OrgUnit[];
  meta: ApiMeta;
}

export interface OrgUnitTreeResponse {
  units: (OrgUnit & { children: OrgUnit[] })[];
}

// ============================================================
// AUDIT LOG API TYPES
// ============================================================

export interface AuditLogListParams extends PaginationParams {
  actorUserId?: string;
  actingRole?: RoleType;
  action?: string;
  objectType?: string;
  objectId?: string;
  dateFrom?: string;
  dateTo?: string;
}

export interface AuditLogListResponse {
  logs: AuditLog[];
  meta: ApiMeta;
}

export interface AuditChainVerificationResponse {
  verified: boolean;
  rowsChecked: number;
  brokenCount: number;
  firstBrokenId?: string;
}

// ============================================================
// FACTOR RESET API TYPES
// ============================================================

export interface FactorResetListParams extends PaginationParams {
  userId?: string;
  status?: FactorResetStatus;
}

export interface FactorResetListResponse {
  requests: FactorResetRequest[];
  meta: ApiMeta;
}

export interface ApproveFactorResetRequest {
  requestId: string;
  approve: boolean;
}

// ============================================================
// APPROVALS API TYPES
// ============================================================

export interface CreateApprovalRequest {
  action: string;
  requesterId: string;
  approver1Id: string;
  approver2Id: string;
  expiresAt: string;
}

export interface CreateApprovalResponse {
  approvalId: string;
}

export interface ApprovalListParams extends PaginationParams {
  requesterId?: string;
  approverId?: string;
  status?: string;
}

export interface ApprovalListResponse {
  approvals: Approval[];
  meta: ApiMeta;
}

export interface DecideApprovalRequest {
  approvalId: string;
  approve: boolean;
}

// ============================================================
// WEBHOOK TYPES
// ============================================================

export interface WebhookPayload<T = unknown> {
  id: string;
  type: string;
  table: string;
  schema: string;
  record: T;
  oldRecord: T | null;
  timestamp: string;
}

export interface OutboxEventPayload {
  eventType: string;
  payload: Record<string, unknown>;
}

// ============================================================
// ERROR CODES
// ============================================================

export const ApiErrorCodes = {
  // Auth errors
  INVALID_CREDENTIALS: 'INVALID_CREDENTIALS',
  EMAIL_NOT_CONFIRMED: 'EMAIL_NOT_CONFIRMED',
  WEAK_PASSWORD: 'WEAK_PASSWORD',
  EMAIL_ALREADY_EXISTS: 'EMAIL_ALREADY_EXISTS',
  MFA_REQUIRED: 'MFA_REQUIRED',
  MFA_INVALID_CODE: 'MFA_INVALID_CODE',
  SESSION_EXPIRED: 'SESSION_EXPIRED',

  // Authorization errors
  INSUFFICIENT_PERMISSIONS: 'INSUFFICIENT_PERMISSIONS',
  ROLE_REQUIRED: 'ROLE_REQUIRED',
  SCOPE_REQUIRED: 'SCOPE_REQUIRED',
  RECUSED: 'RECUSED',
  DELEGATION_EXPIRED: 'DELEGATION_EXPIRED',
  STEP_UP_REQUIRED: 'STEP_UP_REQUIRED',
  STEP_UP_EXPIRED: 'STEP_UP_EXPIRED',
  STEP_UP_INVALID: 'STEP_UP_INVALID',

  // Validation errors
  VALIDATION_ERROR: 'VALIDATION_ERROR',
  INVALID_INPUT: 'INVALID_INPUT',
  MISSING_REQUIRED_FIELD: 'MISSING_REQUIRED_FIELD',
  INVALID_FORMAT: 'INVALID_FORMAT',

  // Resource errors
  NOT_FOUND: 'NOT_FOUND',
  ALREADY_EXISTS: 'ALREADY_EXISTS',
  CONFLICT: 'CONFLICT',
  CONSTRAINT_VIOLATION: 'CONSTRAINT_VIOLATION',

  // Business logic errors
  FORBIDDEN_ROLE_PAIR: 'FORBIDDEN_ROLE_PAIR',
  ROLE_REQUIRES_SCOPE_DATES: 'ROLE_REQUIRES_SCOPE_DATES',
  PLATFORM_ROLE_CANNOT_HAVE_SCOPE: 'PLATFORM_ROLE_CANNOT_HAVE_SCOPE',
  ACTIVE_STAFF_REQUIRES_MFA: 'ACTIVE_STAFF_REQUIRES_MFA',
  D18_ROLE_REQUIRES_WEBAUTHN: 'D18_ROLE_REQUIRES_WEBAUTHN',
  ASSIGNMENT_EXPIRED: 'ASSIGNMENT_EXPIRED',
  ASSIGNMENT_REVOKED: 'ASSIGNMENT_REVOKED',

  // System errors
  INTERNAL_ERROR: 'INTERNAL_ERROR',
  DATABASE_ERROR: 'DATABASE_ERROR',
  EXTERNAL_SERVICE_ERROR: 'EXTERNAL_SERVICE_ERROR',
  RATE_LIMITED: 'RATE_LIMITED',
} as const;

export type ApiErrorCode = (typeof ApiErrorCodes)[keyof typeof ApiErrorCodes];

// ============================================================
// HTTP STATUS CODES
// ============================================================

export const HttpStatus = {
  OK: 200,
  CREATED: 201,
  NO_CONTENT: 204,
  BAD_REQUEST: 400,
  UNAUTHORIZED: 401,
  FORBIDDEN: 403,
  NOT_FOUND: 404,
  CONFLICT: 409,
  UNPROCESSABLE_ENTITY: 422,
  TOO_MANY_REQUESTS: 429,
  INTERNAL_SERVER_ERROR: 500,
  BAD_GATEWAY: 502,
  SERVICE_UNAVAILABLE: 503,
} as const;
