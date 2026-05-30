import { Routes } from '@angular/router';
import { authGuard } from './core/auth/auth.guard';
import { roleGuard } from './core/auth/role.guard';
import { ShellLayout } from './core/layout/shell-layout/shell-layout';

export const routes: Routes = [
  {
    path: 'login',
    loadComponent: () =>
      import('./features/auth/login/login').then((m) => m.Login),
  },
  {
    path: '',
    component: ShellLayout,
    canActivate: [authGuard],
    children: [
      { path: '', pathMatch: 'full', redirectTo: 'dashboard' },
      {
        path: 'dashboard',
        loadComponent: () =>
          import('./features/dashboard/dashboard').then((m) => m.Dashboard),
      },
      {
        path: 'admin',
        canActivate: [roleGuard(['SCHOOL_ADMIN', 'SUPER_ADMIN'])],
        loadChildren: () =>
          import('./features/school-admin/school-admin.routes').then(
            (m) => m.SCHOOL_ADMIN_ROUTES
          ),
      },
      {
        path: 'teacher',
        canActivate: [roleGuard(['TEACHER'])],
        loadChildren: () =>
          import('./features/teacher/teacher.routes').then((m) => m.TEACHER_ROUTES),
      },
      {
        path: 'parent',
        canActivate: [roleGuard(['PARENT'])],
        loadChildren: () =>
          import('./features/parent/parent.routes').then((m) => m.PARENT_ROUTES),
      },
      {
        path: 'student',
        canActivate: [roleGuard(['STUDENT'])],
        loadChildren: () =>
          import('./features/student/student.routes').then((m) => m.STUDENT_ROUTES),
      },
    ],
  },
  { path: '**', redirectTo: 'dashboard' },
];
