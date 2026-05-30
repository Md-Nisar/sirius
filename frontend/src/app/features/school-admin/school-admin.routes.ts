import { Routes } from '@angular/router';

export const SCHOOL_ADMIN_ROUTES: Routes = [
  {
    path: 'students',
    loadComponent: () =>
      import('./students-placeholder/students-placeholder').then(
        (m) => m.StudentsPlaceholder
      ),
  },
  { path: '', pathMatch: 'full', redirectTo: 'students' },
];
