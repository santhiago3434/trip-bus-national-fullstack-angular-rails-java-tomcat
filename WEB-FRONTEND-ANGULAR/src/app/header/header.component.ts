// ============================================================
// DESTINO: src/app/header/header.component.ts
// AÇÃO: SUBSTITUIR o arquivo inteiro por este
// ============================================================
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterModule } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { AuthService } from '@services/auth.service';

@Component({
  selector: 'app-header',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule],
  templateUrl: './header.component.html',
  styleUrls: ['./header.component.scss'],
})
export class HeaderComponent implements OnInit {

  // Controla se o dropdown "Minha Conta" está aberto ou fechado
  menuAberto = false;

  // ⭐ LÓGICA: controla o modal "Tem certeza de que deseja sair?"
  mostrarConfirmSair = false;

  constructor(
    private router: Router,
    public authService: AuthService // public para o HTML poder usar
  ) {}

  ngOnInit(): void { }

  // Abre/fecha o dropdown
  alternarMenu(): void {
    this.menuAberto = !this.menuAberto;
  }

  // Fecha o dropdown (usado ao clicar em um item)
  fecharMenu(): void {
    this.menuAberto = false;
  }

  // ⭐ Passo 1: clicar em "Sign Out" só ABRE o aviso (não desloga ainda)
  abrirConfirmSair(): void {
    this.fecharMenu();
    this.mostrarConfirmSair = true;
  }

  // ⭐ Passo 2a: usuário clicou em "Cancelar" → fecha o aviso, nada acontece
  cancelarSair(): void {
    this.mostrarConfirmSair = false;
  }

  // ⭐ Passo 2b: usuário clicou em "Sim, sair" → AÍ sim desloga
  confirmarSair(): void {
    this.mostrarConfirmSair = false;
    this.authService.logout();
    this.router.navigate(['/home']);
  }

}
