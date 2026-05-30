import { Routes } from '@angular/router';

export const STUDENT_ROUTES: Routes = [
  {
    path: 'assignments',
    loadComponent: () =>
      import('./assignments-placeholder/assignments-placeholder').then(
        (m) => m.AssignmentsPlaceholder
      ),
  },
  { path: '', pathMatch: 'full', redirectTo: 'assignments' },
];
