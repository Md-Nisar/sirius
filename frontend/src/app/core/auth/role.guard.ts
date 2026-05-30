import { CanActivateFn, Router } from '@angular/router';
import { inject } from '@angular/core';
import { AuthService } from './auth.service';

export const roleGuard = (allowed: string[]): CanActivateFn => () => {
  const auth = inject(AuthService);
  const router = inject(Router);
  if (allowed.some((role) => auth.hasRole(role))) {
    return true;
  }
  return router.createUrlTree(['/dashboard']);
};
