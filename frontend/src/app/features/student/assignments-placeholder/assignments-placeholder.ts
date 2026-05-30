import { Component } from '@angular/core';
import { MatCardModule } from '@angular/material/card';

@Component({
  selector: 'app-assignments-placeholder',
  standalone: true,
  imports: [MatCardModule],
  template: `
    <mat-card>
      <mat-card-title>Assignments</mat-card-title>
      <mat-card-content>View and submit assignments — coming in Sprint 6.</mat-card-content>
    </mat-card>
  `,
})
export class AssignmentsPlaceholder {}
