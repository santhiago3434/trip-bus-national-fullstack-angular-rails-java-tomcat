// ============================================================
// DESTINO: src/app/services/auth.interceptor.ts
// Anexa o token JWT em toda requisição E trata 401 (sessão revogada).
// ============================================================
import { HttpInterceptorFn, HttpErrorResponse } from '@angular/common/http';
import { inject } from '@angular/core';
import { Router } from '@angular/router';
import { catchError, throwError } from 'rxjs';

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const router = inject(Router);
  const token = localStorage.getItem('token');

  if (token) {
    req = req.clone({
      setHeaders: { Authorization: `Bearer ${token}` },
    });
  }

  return next(req).pipe(
    catchError((err: HttpErrorResponse) => {
      // ⭐ LÓGICA: 401 numa requisição AUTENTICADA = token revogado/expirado
      // (ex.: a senha foi trocada → token_version mudou). Limpa e manda relogar.
      // Só age se havia token (não mexe no 401 de login com senha errada).
      if (err.status === 401 && token) {
        localStorage.removeItem('token');
        localStorage.removeItem('user');
        router.navigate(['/login'], { queryParams: { sessaoExpirada: '1' } });
      }
      return throwError(() => err);
    })
  );
};
