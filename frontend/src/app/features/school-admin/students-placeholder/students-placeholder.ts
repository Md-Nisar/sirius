import { Component } from '@angular/core';
import { MatCardModule } from '@angular/material/card';

@Component({
  selector: 'app-students-placeholder',
  standalone: true,
  imports: [MatCardModule],
  template: `
    <mat-card>
      <mat-card-title>Students</mat-card-title>
      <mat-card-content>Student management module — coming in Sprint 3.</mat-card-content>
    </mat-card>
  `,
})
export class StudentsPlaceholder {}
