import { Routes } from '@angular/router';

export const TEACHER_ROUTES: Routes = [
  {
    path: 'attendance',
    loadComponent: () =>
      import('./attendance-placeholder/attendance-placeholder').then(
        (m) => m.AttendancePlaceholder
      ),
  },
  { path: '', pathMatch: 'full', redirectTo: 'attendance' },
];
