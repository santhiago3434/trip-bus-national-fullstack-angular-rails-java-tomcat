// ============================================================
// DESTINO: src/app/pages/minha-conta/minha-conta.component.ts
// AÇÃO: SUBSTITUIR o arquivo inteiro
// ============================================================
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterModule } from '@angular/router';
import { AuthService } from '@services/auth.service';
 
@Component({
  selector: 'app-minha-conta',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule],
  templateUrl: './minha-conta.component.html',
  styleUrls: ['./minha-conta.component.scss'],
})
export class MinhaContaComponent implements OnInit {
  name = '';
  email = '';
  isSaving = false;
  successMessage = '';
  errorMessage = '';

  // troca de senha (logado)
  currentPassword = '';
  newPassword = '';
  confirmPassword = '';
  isChangingPassword = false;
  pwdSuccess = '';
  pwdError = '';
 
  constructor(public authService: AuthService, private router: Router) {}
 
  ngOnInit(): void {
    // 1. Show localStorage data immediately (no network wait)
    const u = this.authService.user;
    if (u) {
      this.name = u.name;
      this.email = u.email;
    }
 
    // 2. Fetch the official version from MariaDB (source of truth)
    this.authService.getProfile().subscribe({
      next: (profile) => {
        this.name = profile.name;
        this.email = profile.email;
      },
      error: () => {
        // If it fails (e.g. expired token), keep local data
      },
    });
  }
 
  save(): void {
    if (this.isSaving) return;
    this.isSaving = true;
    this.successMessage = '';
    this.errorMessage = '';
 
    this.authService.updateProfile(this.name.trim(), this.email.trim()).subscribe({
      next: (res) => {
        this.successMessage = res.message || 'Profile updated successfully!';
        this.isSaving = false;
      },
      error: (e: any) => {
        this.errorMessage = e.error?.errors?.[0]
          ?? (e.status === 401 ? 'Session expired. Please log in again.' : 'Failed to save. Please try again.');
        this.isSaving = false;
      },
    });
  }
  changePassword(): void {
    if (this.isChangingPassword) return;
    this.pwdSuccess = '';
    this.pwdError = '';

    // ⭐ validações no cliente antes de ir ao servidor
    if (this.newPassword.length < 8) {
      this.pwdError = 'A nova senha deve ter no mínimo 8 caracteres.';
      return;
    }
    if (this.newPassword !== this.confirmPassword) {
      this.pwdError = 'A confirmação não bate com a nova senha.';
      return;
    }

    this.isChangingPassword = true;
    this.authService.changePassword(this.currentPassword, this.newPassword).subscribe({
      next: (res) => {
        this.pwdSuccess = res.message || 'Senha alterada com sucesso!';
        this.currentPassword = '';
        this.newPassword = '';
        this.confirmPassword = '';
        this.isChangingPassword = false;
        // ⭐ a troca invalidou a sessão (token_version) → desloga e manda relogar
        setTimeout(() => {
          this.authService.logout();
          this.router.navigate(['/login'], { queryParams: { senhaAlterada: '1' } });
        }, 1500);
      },
      error: (e: any) => {
        // mostra a mensagem do backend (senha atual incorreta / já usada / etc.)
        this.pwdError = e.error?.error ?? e.error?.errors?.[0] ?? 'Não foi possível alterar a senha.';
        this.isChangingPassword = false;
      },
    });
  }
}

 