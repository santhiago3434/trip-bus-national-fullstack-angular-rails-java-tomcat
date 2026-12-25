// DESTINO: src/app/pages/login/login.component.ts
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterModule, ActivatedRoute } from '@angular/router';
import { AuthService } from '@services/auth.service';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule],
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.scss'],
})
export class LoginComponent implements OnInit {
  email = '';
  senha = '';
  erro = '';
  aviso = '';   // banner informativo (senha alterada / sessão expirada)
  carregando = false;
  mostrarSenha = false;   // olhinho: alterna o input entre 'password' e 'text'

  constructor(
    private authService: AuthService,
    private router: Router,
    private route: ActivatedRoute
  ) { }

  ngOnInit(): void {
    const q = this.route.snapshot.queryParamMap;
    if (q.get('senhaAlterada')) {
      this.aviso = 'Senha alterada com sucesso! Faça login novamente.';
    } else if (q.get('sessaoExpirada')) {
      this.aviso = 'Sua sessão expirou. Por favor, entre novamente.';
    }
  }

  entrar(): void {
    if (this.carregando) return;
    this.erro = '';
    this.carregando = true;

    this.authService.login(this.email, this.senha).subscribe({
      next: () => this.router.navigate(['/home']),
      error: (e) => {
        if (e.status === 401) {
          this.erro = 'E-mail ou senha inválidos.';
        } else if (e.status === 403) {
          // Conta ainda nao confirmada por e-mail
          this.erro = e.error?.error ?? 'Confirme seu e-mail antes de entrar.';
        } else {
          this.erro = 'Erro ao conectar com o servidor. O Rails está rodando?';
        }
        this.carregando = false;
      },
    });
  }
}
