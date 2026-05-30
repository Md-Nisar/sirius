import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatCardModule } from '@angular/material/card';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatButtonModule } from '@angular/material/button';
import { HttpErrorResponse } from '@angular/common/http';
import { AuthService } from '../../../core/auth/auth.service';
import { HealthService } from '../../../core/api/health.service';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [
    ReactiveFormsModule,
    MatCardModule,
    MatFormFieldModule,
    MatInputModule,
    MatButtonModule,
  ],
  templateUrl: './login.html',
  styleUrl: './login.scss',
})
export class Login {
  private readonly fb = inject(FormBuilder);
  private readonly auth = inject(AuthService);
  private readonly health = inject(HealthService);

  readonly apiStatus = signal<string>('checking...');
  readonly loading = signal(false);
  readonly errorMessage = signal<string | null>(null);

  readonly form = this.fb.nonNullable.group({
    schoolCode: ['DEMO', [Validators.required]],
    email: ['admin@school.local', [Validators.required, Validators.email]],
    password: ['password', [Validators.required, Validators.minLength(8)]],
  });

  constructor() {
    this.health.check().subscribe({
      next: (res) => this.apiStatus.set(res.data.status),
      error: () => this.apiStatus.set('offline'),
    });
  }

  submit(): void {
    if (this.form.invalid) {
      return;
    }
    this.loading.set(true);
    this.errorMessage.set(null);
    const { email, password, schoolCode } = this.form.getRawValue();
    this.auth.login(email, password, schoolCode).subscribe({
      next: () => this.loading.set(false),
      error: (err: HttpErrorResponse) => {
        this.loading.set(false);
        const message =
          err.error?.message ?? err.error?.errors?.[0]?.message ?? 'Sign in failed. Check your credentials.';
        this.errorMessage.set(message);
      },
    });
  }
}
