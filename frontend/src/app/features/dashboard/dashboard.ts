import { Component, inject } from '@angular/core';
import { MatCardModule } from '@angular/material/card';
import { AuthService } from '../../core/auth/auth.service';
import { HealthService } from '../../core/api/health.service';

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [MatCardModule],
  templateUrl: './dashboard.html',
  styleUrl: './dashboard.scss',
})
export class Dashboard {
  readonly auth = inject(AuthService);
  private readonly health = inject(HealthService);

  apiStatus = '...';

  constructor() {
    this.health.check().subscribe({
      next: (r) => (this.apiStatus = r.data.status),
      error: () => (this.apiStatus = 'offline'),
    });
  }
}
