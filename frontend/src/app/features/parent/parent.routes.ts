import { Routes } from '@angular/router';

export const PARENT_ROUTES: Routes = [
  {
    path: 'overview',
    loadComponent: () =>
      import('./overview-placeholder/overview-placeholder').then((m) => m.OverviewPlaceholder),
  },
  { path: '', pathMatch: 'full', redirectTo: 'overview' },
];
