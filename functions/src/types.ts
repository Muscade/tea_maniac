export interface AutoFillRequest {
  photoBase64: string;
  locale: 'ru' | 'en';
}

export interface AutoFillResponse {
  name: string | null;
  brand: string | null;
  teaType: string | null;
  country: string | null;
  tags: string[];
  notes: string | null;
  confidence: 'high' | 'medium' | 'low';
}

export interface SetRoleRequest {
  targetUid: string;
  role: 'admin' | 'viewer';
}

export interface FunctionsError {
  code: string;
  message: string;
}
