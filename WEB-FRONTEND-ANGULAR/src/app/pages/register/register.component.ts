// ============================================================
// DESTINO: src/app/pages/register/register.component.ts
// ============================================================
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterModule, Router } from '@angular/router';
import { AuthService } from '@services/auth.service';

@Component({
  selector: 'app-register',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule],
  templateUrl: './register.component.html',
  styleUrls: ['./register.component.scss'],
})
export class RegisterComponent {
  name = '';
  email = '';
  cpf = '';
  password = '';
  confirmPassword = '';
  isLoading = false;
  successMessage = '';
  errorMessage = '';
  fieldErrors: { [k: string]: string } = {};   // erros por campo (email, cpf...)
  mostrarSenha = false;   // olhinho: alterna os campos de senha entre 'password' e 'text'

  constructor(private authService: AuthService, private router: Router) { }

  register(): void {
    if (this.isLoading) return;

    if (this.password !== this.confirmPassword) {
      this.errorMessage = 'Passwords do not match.';
      return;
    }

    this.isLoading = true;
    this.successMessage = '';
    this.errorMessage = '';
    this.fieldErrors = {};

    this.authService.register(this.name.trim(), this.email.trim(), this.cpf.trim(), this.password).subscribe({
      next: (res) => {
        // Conta criada como PENDENTE. Mostra a mensagem e manda pro login
        // (o usuario confirma pelo link que chegou no e-mail).
        this.successMessage = res.message ?? 'Conta criada! Confirme seu e-mail para ativar a conta.';
        this.isLoading = false;
        setTimeout(() => this.router.navigate(['/login']), 3000);
      },
      error: (e) => {
        this.fieldErrors = e.error?.fields ?? {};
        // Só mostra a caixa geral vermelha se NÃO houver erro por campo
        // (senão ficaria duplicado com a mensagem embaixo do campo).
        const temErroDeCampo = Object.keys(this.fieldErrors).length > 0;
        this.errorMessage = temErroDeCampo ? '' : (e.error?.error ?? 'Não foi possível cadastrar. Tente novamente.');
        this.isLoading = false;
      },
    });
  }
}
