export interface ApiResponse<T> {
  success: boolean;
  message: string | null;
  data: T;
}

export interface UserProfile {
  uuid: string;
  email: string;
  firstName: string;
  lastName: string;
  schoolId: number | null;
  schoolCode: string | null;
  roles: string[];
}

export interface AuthTokenResponse {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
  user: UserProfile;
}

export interface LoginRequest {
  email: string;
  password: string;
  schoolCode?: string;
}
