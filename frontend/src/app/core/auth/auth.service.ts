import { Injectable, computed, inject, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Router } from '@angular/router';
import { Observable, catchError, map, tap, throwError } from 'rxjs';
import { environment } from '../../../environments/environment';
import {
  ApiResponse,
  AuthTokenResponse,
  LoginRequest,
  UserProfile,
} from './auth.models';

const ACCESS_TOKEN_KEY = 'sirius_access_token';
const REFRESH_TOKEN_KEY = 'sirius_refresh_token';
const USER_KEY = 'sirius_user';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly http = inject(HttpClient);
  private readonly router = inject(Router);

  private readonly tokenSignal = signal<string | null>(localStorage.getItem(ACCESS_TOKEN_KEY));
  private readonly userSignal = signal<UserProfile | null>(this.loadStoredUser());

  readonly isAuthenticated = computed(() => !!this.tokenSignal());
  readonly currentUser = computed(() => this.userSignal());
  readonly roles = computed(() => this.userSignal()?.roles ?? []);

  constructor() {
    if (this.tokenSignal() && !this.userSignal()) {
      this.fetchMe().subscribe();
    }
  }

  getAccessToken(): string | null {
    return this.tokenSignal();
  }

  hasRole(role: string): boolean {
    return this.roles().includes(role);
  }

  login(email: string, password: string, schoolCode?: string): Observable<void> {
    const body: LoginRequest = { email, password, schoolCode: schoolCode || undefined };
    return this.http
      .post<ApiResponse<AuthTokenResponse>>(`${environment.apiUrl}/auth/login`, body)
      .pipe(
        tap((res) => this.storeSession(res.data)),
        map(() => undefined),
        tap(() => void this.router.navigate(['/dashboard'])),
        catchError((err) => throwError(() => err))
      );
  }

  refresh(): Observable<void> {
    const refreshToken = localStorage.getItem(REFRESH_TOKEN_KEY);
    if (!refreshToken) {
      return throwError(() => new Error('No refresh token'));
    }
    return this.http
      .post<ApiResponse<AuthTokenResponse>>(`${environment.apiUrl}/auth/refresh`, {
        refreshToken,
      })
      .pipe(
        tap((res) => this.storeSession(res.data)),
        map(() => undefined)
      );
  }

  fetchMe(): Observable<UserProfile> {
    return this.http.get<ApiResponse<UserProfile>>(`${environment.apiUrl}/auth/me`).pipe(
      tap((res) => {
        this.userSignal.set(res.data);
        localStorage.setItem(USER_KEY, JSON.stringify(res.data));
      }),
      map((res) => res.data),
      catchError(() => {
        this.clearSession();
        return throwError(() => new Error('Session expired'));
      })
    );
  }

  logout(): void {
    const refreshToken = localStorage.getItem(REFRESH_TOKEN_KEY);
    if (refreshToken) {
      this.http
        .post(`${environment.apiUrl}/auth/logout`, { refreshToken })
        .subscribe({ error: () => undefined });
    }
    this.clearSession();
    void this.router.navigate(['/login']);
  }

  private storeSession(tokens: AuthTokenResponse): void {
    localStorage.setItem(ACCESS_TOKEN_KEY, tokens.accessToken);
    localStorage.setItem(REFRESH_TOKEN_KEY, tokens.refreshToken);
    localStorage.setItem(USER_KEY, JSON.stringify(tokens.user));
    this.tokenSignal.set(tokens.accessToken);
    this.userSignal.set(tokens.user);
  }

  private clearSession(): void {
    localStorage.removeItem(ACCESS_TOKEN_KEY);
    localStorage.removeItem(REFRESH_TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
    this.tokenSignal.set(null);
    this.userSignal.set(null);
  }

  private loadStoredUser(): UserProfile | null {
    const raw = localStorage.getItem(USER_KEY);
    if (!raw) {
      return null;
    }
    try {
      return JSON.parse(raw) as UserProfile;
    } catch {
      return null;
    }
  }
}
