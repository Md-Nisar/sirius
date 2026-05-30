import { Component } from '@angular/core';
import { MatCardModule } from '@angular/material/card';

@Component({
  selector: 'app-overview-placeholder',
  standalone: true,
  imports: [MatCardModule],
  template: `
    <mat-card>
      <mat-card-title>Parent Portal</mat-card-title>
      <mat-card-content>Child attendance and grades — coming soon.</mat-card-content>
    </mat-card>
  `,
})
export class OverviewPlaceholder {}
