import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule, ActivatedRoute } from '@angular/router';
import { AuthService } from '@services/auth.service';

@Component({
  selector: 'app-confirm-account',
  standalone: true,
  imports: [CommonModule, RouterModule],
  templateUrl: './confirm-account.component.html',
  styleUrls: ['./confirm-account.component.scss'],
})
export class ConfirmAccountComponent implements OnInit {
  loading = true;
  successMessage = '';
  errorMessage = '';

  constructor(private authService: AuthService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    // Lê o token da URL: /confirmar-conta?token=xxxxx
    const token = this.route.snapshot.queryParamMap.get('token') ?? '';
    if (!token) {
      this.loading = false;
      this.errorMessage = 'Link de confirmação inválido.';
      return;
    }
    this.authService.confirmAccount(token).subscribe({
      next: (res) => { this.successMessage = res.message; this.loading = false; },
      error: (e) => { this.errorMessage = e.error?.error ?? 'Link inválido ou já utilizado.'; this.loading = false; },
    });
  }
}
