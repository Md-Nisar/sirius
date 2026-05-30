import { Component } from '@angular/core';
import { MatCardModule } from '@angular/material/card';

@Component({
  selector: 'app-attendance-placeholder',
  standalone: true,
  imports: [MatCardModule],
  template: `
    <mat-card>
      <mat-card-title>Attendance</mat-card-title>
      <mat-card-content>Daily attendance — coming in Sprint 5.</mat-card-content>
    </mat-card>
  `,
})
export class AttendancePlaceholder {}
