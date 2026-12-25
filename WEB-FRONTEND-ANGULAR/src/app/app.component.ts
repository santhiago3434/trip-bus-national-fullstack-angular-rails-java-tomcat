import { Component, signal } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { FooterComponent } from './footer/footer.component';
import { HeaderComponent } from './header/header.component';
import { CookieBannerComponent } from './cookie-banner/cookie-banner.component';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [
    RouterOutlet,
    CookieBannerComponent,
    HeaderComponent,
    FooterComponent
  ],
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.scss'],
})
export class AppComponent {
  // Usar signal é mais performático para o Angular moderno.
  title = signal('TRIP-BUS-NATIONAL');

  mostrarPainel = false;

  abrirPainelCookies() {
    this.mostrarPainel = true;
  }

  fecharPainelCookies() {
    this.mostrarPainel = false;
  }

  direcionarParaWhatsapp() {
    const telefone = "5513991889820";
    const mensagem = "Olá! Estou navegando no site da Trip Bus e gostaria de tirar uma dúvida.";
    const url = `https://wa.me/${telefone}?text=${encodeURIComponent(mensagem)}`;
    window.open(url, '_blank');
  }
}
